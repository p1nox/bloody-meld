// Times how long a program takes to show a finished window, the same way for any program. Part of
// `make bench`; see docs/benchmarks.md.
//
//   timer <picture.png> <program> [arguments...]
//
// It starts the program, records only the windows of the processes it started, and waits until the picture
// stops changing and the processes stop working. The end is the last real change of the picture: a blinking
// cursor, which only goes back and forth, isn't one. Then it saves the last picture, adds up the physical footprint of those processes, stops them, and
// prints one line of JSON. Anything that makes a number untrustworthy is an error, with no number: exit
// code 3 when another program came to the front, so the run can be repeated, and 1 for anything else.
import AppKit
import Darwin
import ScreenCaptureKit

let settle = 3.0  // seconds without a real change
let idle = 0.1  // share of one core that still counts as waiting, over those seconds
let limit = 300.0  // seconds before giving up

func fail(_ why: String) -> Never {
  FileHandle.standardError.write("timer: \(why)\n".data(using: .utf8)!)
  exit(1)
}

func now() -> Double { Double(clock_gettime_nsec_np(CLOCK_UPTIME_RAW)) / 1e9 }

/// Every process below `root`, and `root` itself.
func tree(_ root: pid_t) -> Set<pid_t> {
  var size = 0
  var mib = [CTL_KERN, KERN_PROC, KERN_PROC_ALL]
  sysctl(&mib, 3, nil, &size, nil, 0)
  var procs = [kinfo_proc](repeating: kinfo_proc(), count: size / MemoryLayout<kinfo_proc>.stride + 16)
  size = procs.count * MemoryLayout<kinfo_proc>.stride
  guard sysctl(&mib, 3, &procs, &size, nil, 0) == 0 else { return [root] }
  let all = procs.prefix(size / MemoryLayout<kinfo_proc>.stride)
  var found: Set<pid_t> = [root]
  var grew = true
  while grew {
    grew = false
    for p in all where !found.contains(p.kp_proc.p_pid) && found.contains(p.kp_eproc.e_ppid) {
      found.insert(p.kp_proc.p_pid)
      grew = true
    }
  }
  return found
}

/// Physical footprint, which counts shared memory once, unlike the RSS that `ps` shows.
func footprint(_ pid: pid_t) -> UInt64? {
  var info = rusage_info_v4()
  let ok = withUnsafeMutablePointer(to: &info) {
    $0.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) { proc_pid_rusage(pid, RUSAGE_INFO_V4, $0) }
  }
  return ok == 0 ? info.ri_phys_footprint : nil
}

/// Processor time used so far, in seconds. The kernel counts it in ticks of the machine's clock.
func cpu(_ pid: pid_t) -> Double {
  var info = rusage_info_v4()
  let ok = withUnsafeMutablePointer(to: &info) {
    $0.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) { proc_pid_rusage(pid, RUSAGE_INFO_V4, $0) }
  }
  guard ok == 0 else { return 0 }
  var base = mach_timebase_info_data_t()
  mach_timebase_info(&base)
  return Double(info.ri_user_time + info.ri_system_time) * Double(base.numer) / Double(base.denom) / 1e9
}

/// A small grey copy of a picture, enough to see what changed.
func small(_ image: CGImage) -> [UInt8] {
  let (w, h) = (image.width / 4, image.height / 4)
  var px = [UInt8](repeating: 0, count: w * h)
  let ctx = CGContext(
    data: &px, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w, space: CGColorSpaceCreateDeviceGray(),
    bitmapInfo: CGImageAlphaInfo.none.rawValue)!
  ctx.interpolationQuality = .low
  ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
  return px
}

func same(_ a: [UInt8], _ b: [UInt8]) -> Bool {
  guard a.count == b.count else { return false }
  var differ = 0
  for i in 0..<a.count where abs(Int(a[i]) - Int(b[i])) > 8 { differ += 1 }
  return differ == 0
}

func save(_ image: CGImage, _ path: String) {
  let url = URL(fileURLWithPath: path) as CFURL
  guard let dest = CGImageDestinationCreateWithURL(url, "public.png" as CFString, 1, nil) else {
    fail("can't write \(path)")
  }
  CGImageDestinationAddImage(dest, image, nil)
  if !CGImageDestinationFinalize(dest) { fail("can't write \(path)") }
}

func stop(_ pids: Set<pid_t>) {
  for p in pids { kill(p, SIGTERM) }
  let until = now() + 3
  while now() < until && pids.contains(where: { kill($0, 0) == 0 }) { usleep(50_000) }
  for p in pids where kill(p, 0) == 0 { kill(p, SIGKILL) }
}

@main struct Timer {
  static func main() async {
    let args = CommandLine.arguments
    guard args.count >= 3 else { fail("usage: timer <picture.png> <program> [arguments...]") }
    let session = CGSessionCopyCurrentDictionary() as? [String: Any] ?? [:]
    if session["CGSSessionScreenIsLocked"] as? Bool == true { fail("the screen is locked") }
    if !CGPreflightScreenCaptureAccess() {
      CGRequestScreenCaptureAccess()
      fail("allow screen recording for the program you run this from, in System Settings > Privacy & Security")
    }
    guard let display = try? await SCShareableContent.current.displays.first(where: { $0.displayID == CGMainDisplayID() })
    else { fail("can't find the main display") }
    let config = SCStreamConfiguration()
    config.width = display.width * 2
    config.height = display.height * 2
    config.showsCursor = false

    let child = Process()
    child.executableURL = URL(fileURLWithPath: args[2])
    child.arguments = Array(args[3...])
    child.standardOutput = FileHandle.nullDevice
    child.standardError = FileHandle.nullDevice
    let before = NSWorkspace.shared.frontmostApplication?.processIdentifier ?? 0
    let start = now()
    do { try child.run() } catch { fail("can't start \(args[2]): \(error)") }
    let root = child.processIdentifier
    // Helpers can outlive the program, or leave it, so remember all of them.
    var started: Set<pid_t> = [root]

    var last: CGImage? = nil
    var seen: [[UInt8]] = []  // the last distinct pictures, newest last
    var changed: Double? = nil
    var shown = 0  // frames with a window
    var used: [(at: Double, cpu: Double)] = []  // processor time of all of them, over time
    while true {
      let at = now()
      if at - start > limit { stop(started); fail("the picture never stopped changing in \(Int(limit)) seconds") }
      if !child.isRunning { stop(started); fail("\(args[2]) stopped by itself, with code \(child.terminationStatus)") }
      started.formUnion(tree(root))
      guard let content = try? await SCShareableContent.excludingDesktopWindows(true, onScreenWindowsOnly: true) else {
        continue
      }
      let windows = content.windows.filter {
        guard let app = $0.owningApplication else { return false }
        return started.contains(app.processID) && $0.frame.width > 50 && $0.frame.height > 50
      }
      if windows.isEmpty {
        usleep(20_000)
        continue
      }
      let filter = SCContentFilter(display: display, including: windows)
      guard let image = try? await SCScreenshotManager.captureImage(contentFilter: filter, configuration: config) else {
        continue
      }
      shown += 1
      let look = small(image)
      if seen.isEmpty || !same(look, seen[seen.count - 1]) {
        // Back to one of the two before, as a blinking cursor does, isn't a real change.
        let blink = seen.count >= 2 && same(look, seen[seen.count - 2])
        if !blink { changed = at }
        seen.append(look)
        if seen.count > 4 { seen.removeFirst() }
      }
      last = image
      let t = now()
      used.append((t, started.reduce(0) { $0 + cpu($1) }))
      // A program that is still working with a picture that doesn't change, as when its window stops
      // drawing while it computes, isn't finished.
      let then = used.last(where: { $0.at <= t - settle })
      let busy = then.map { (used[used.count - 1].cpu - $0.cpu) / (t - $0.at) > idle } ?? true
      if let c = changed, t - c > settle, shown > 5, !busy { break }
    }
    let pids = started.union(tree(root))
    var bytes: UInt64 = 0
    for p in pids { bytes += footprint(p) ?? 0 }
    // Another program that came to the front took time from what was timed.
    let app = NSWorkspace.shared.frontmostApplication
    let front = app?.processIdentifier ?? 0
    let disturbed = front != before && !pids.contains(front)
    stop(pids)
    guard let image = last, let end = changed else { fail("no picture") }
    save(image, args[1])
    if disturbed {
      FileHandle.standardError.write("timer: \(app?.localizedName ?? "another program") came to the front; run it again\n".data(using: .utf8)!)
      exit(3)
    }
    print(
      String(
        format: "{\"seconds\": %.3f, \"memory_mb\": %.1f, \"processes\": %d}", end - start, Double(bytes) / 1048576,
        pids.count))
  }
}
