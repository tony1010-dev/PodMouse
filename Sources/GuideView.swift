import AppKit
import SwiftUI

/// 실행하면 뜨는 메인 창: 시작하기 / 조작법 / 설정
struct MainView: View {
    let controller: AppController
    @ObservedObject var state = AppState.shared
    @ObservedObject var settings = Settings.shared

    var body: some View {
        TabView(selection: $state.guideTab) {
            StartView(controller: controller)
                .tabItem { Label(L("시작하기", "Get Started", "开始使用"), systemImage: "play.circle") }
                .tag(0)
            ControlsView(controller: controller)
                .tabItem { Label(L("조작법", "Controls", "操作说明"), systemImage: "hand.point.up.left") }
                .tag(1)
            SettingsView(controller: controller)
                .tabItem { Label(L("설정", "Settings", "设置"), systemImage: "slider.horizontal.3") }
                .tag(2)
        }
        .padding(.top, 8)
        .frame(minWidth: 680, minHeight: 720)
    }
}

// MARK: - 시작하기

private struct StartView: View {
    let controller: AppController
    @ObservedObject var state = AppState.shared
    @ObservedObject var settings = Settings.shared
    @ObservedObject var t = Telemetry.shared

    private struct Step: Identifiable {
        let id: Int
        let title: String
        let how: String
        let done: Bool
        var button: (String, () -> Void)? = nil
    }

    private var steps: [Step] {
        let a = { settings.action(for: $0).label }
        return [
            Step(id: 1, title: L("손쉬운 사용 권한 허용", "Allow Accessibility access", "允许“辅助功能”权限"), how: L("커서를 움직이고 클릭하려면 필요해요. 시스템 설정에서 PodMouse를 켜주세요.", "Needed to move the cursor and click. Turn on PodMouse in System Settings.", "移动光标和点击都需要它。请在系统设置里打开 PodMouse。"),
                 done: state.accessibilityOK,
                 button: state.accessibilityOK ? nil : (L("설정 열기", "Open Settings", "打开设置"), {
                     controller.checkAccessibility(prompt: true)
                     NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
                 })),
            Step(id: 2, title: L("에어팟 귀에 착용", "Put your AirPods in", "请戴上 AirPods"), how: L("양쪽 다 끼면 헤드 트래킹이 시작돼요. 처음엔 '동작 및 피트니스' 권한을 물어봐요.", "Head tracking starts once both are in your ears. The first time, macOS asks for Motion & Fitness access.", "两只耳机都戴上后就开始头部追踪。第一次会弹窗询问“运动与健身”权限。"),
                 done: t.receiving),
            Step(id: 3, title: L("마우스 모드 켜기", "Turn on mouse mode", "开启鼠标模式"), how: L("⌃⌥M 을 누르거나, 고개를 좌우로 빠르게 도리도리 하세요. 다시 하면 꺼져요.", "Press ⌃⌥M or quickly shake your head side to side. Do it again to turn it off.", "按 ⌃⌥M，或者快速左右摇头。再来一次就关闭。"),
                 done: state.mouseEnabled,
                 button: state.mouseEnabled ? nil : (L("지금 켜기", "Turn On", "开启"), { controller.setMouse(true) })),
            Step(id: 4, title: L("고개를 살짝 돌리고 있기 → 그쪽으로 커서 이동", "Keep your head slightly turned → the cursor moves that way", "头微微偏向一边 → 光标往那边走"),
                 how: L("노트북 정면을 보고 ⌃⌥R 로 커서를 정중앙에 두세요. 정면에서 고개를 조금 돌리거나 숙이고 있으면 그쪽으로 계속 가고, 정면으로 돌아오면 멈춰요. 멈춤 위치가 어긋나면 ⌃⌥ / 한 번.", "Face your laptop and press ⌃⌥R to center the cursor. Keep your head turned or tilted a little and the cursor keeps moving that way; face forward again to stop. If the rest position drifts, press ⌃⌥ / once.", "正对电脑屏幕按 ⌃⌥R，光标回到正中央。头稍微转开或低一点并保持住，光标就一直往那边走；转回正前方就停下。如果停的位置偏了，按一下 ⌃⌥ /。"),
                 done: t.cursorMovedByHead),
            Step(id: 5, title: L("⌃⌥ , (쉼표) → 왼쪽 클릭", "⌃⌥ , (comma) → left click", "⌃⌥ ,（逗号）→ 左键点击"), how: L("아래 연습 영역에 커서를 두고 Control+Option+쉼표. 꾹 누른 채 고개를 움직이면 드래그돼요. 빠르게 두 번 = 더블클릭.", "Put the cursor over the practice area below and press Control+Option+Comma. Hold it and move your head to drag. Press twice quickly to double-click.", "把光标放到下面的练习区，按 Control+Option+逗号。按住不放再转头就是拖动。快速按两下 = 双击。"),
                 done: state.practiced.contains("hotkeyLeft")),
            Step(id: 6, title: L("⌃⌥ . (마침표) → 오른쪽 클릭", "⌃⌥ . (period) → right click", "⌃⌥ .（句号）→ 右键点击"), how: L("Control+Option+마침표. 쉼표 바로 오른쪽 키예요.", "Control+Option+Period — the key right next to the comma.", "Control+Option+句号，就是逗号右边那个键。"),
                 done: state.practiced.contains("hotkeyRight")),
            Step(id: 7, title: L("에어팟 기둥 1번 → \(a(.stemSingle)),  2번 → \(a(.stemDouble))", "AirPods stem ×1 → \(a(.stemSingle)),  ×2 → \(a(.stemDouble))", "捏耳机柄 1 下 → \(a(.stemSingle))，2 下 → \(a(.stemDouble))"),
                 how: L("마우스 모드가 켜져 있을 때만 동작해요 (꺼지면 음악 재생/정지로 돌아가요). 양쪽 어느 에어팟을 눌러도 같아요.", "Only works while mouse mode is on (otherwise it's play/pause again). Either AirPod works the same.", "只在鼠标模式开启时有效（关掉后恢复成播放/暂停）。左右哪只耳机都一样。"),
                 done: state.practiced.contains(PodTrigger.stemSingle.rawValue) || state.practiced.contains(PodTrigger.stemDouble.rawValue)),
            Step(id: 8, title: L("⌃⌥V 또는 기둥 3번 → 음성 입력", "⌃⌥V or stem ×3 → voice input", "⌃⌥V 或捏 3 下耳机柄 → 语音输入"), how: L("말하고 나서 한 번 더 누르면 지금 창에 입력돼요. ⌃⌥V 를 꾹 누르고 말하면 손을 떼는 순간 입력돼요.", "Speak, then press again to type it into the current window. Or hold ⌃⌥V while you speak — it's typed the moment you let go.", "说完再按一次，文字就输入到当前窗口。也可以按住 ⌃⌥V 说话，松手立刻输入。"),
                 done: state.voiceUsed),
        ]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                checklist
                PracticePad()
                footer
            }
            .padding(24)
        }
    }

    private var header: some View {
        HStack(spacing: 16) {
            Image(systemName: "airpods.gen4")
                .font(.system(size: 40))
                .foregroundStyle(.tint)
            VStack(alignment: .leading, spacing: 4) {
                Text("PodMouse").font(.largeTitle.bold())
                Text(L("에어팟을 낀 채로 고개로 커서를 움직이고, 동작으로 클릭하고, 말로 코딩해요.", "Move the cursor with your head, click with gestures, and code with your voice — just by wearing your AirPods.", "戴着 AirPods，转头移动光标、用动作点击、开口说话写代码。"))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                controller.setMouse(!state.mouseEnabled)
            } label: {
                Label(state.mouseEnabled ? L("마우스 모드 켜짐", "Mouse Mode On", "鼠标模式：开") : L("마우스 모드 꺼짐", "Mouse Mode Off", "鼠标模式：关"),
                      systemImage: state.mouseEnabled ? "cursorarrow.motionlines" : "cursorarrow.slash")
                    .frame(minWidth: 150)
                    .padding(.vertical, 4)
            }
            .buttonStyle(.borderedProminent)
            .tint(state.mouseEnabled ? .green : .gray)
            .controlSize(.large)
        }
    }

    private var checklist: some View {
        let s = steps
        let done = s.filter(\.done).count
        return GroupBox {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text(L("따라 해보기", "Try It Step by Step", "跟着一步步试")).font(.headline)
                    Spacer()
                    Text("\(done) / \(s.count)").monospacedDigit().foregroundStyle(.secondary)
                    ProgressView(value: Double(done), total: Double(s.count)).frame(width: 120)
                }
                .padding(.bottom, 8)
                ForEach(s) { step in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: step.done ? "checkmark.circle.fill" : "\(step.id).circle")
                            .font(.title2)
                            .foregroundStyle(step.done ? Color.green : Color.secondary)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(step.title).font(.body.weight(.semibold))
                                .strikethrough(step.done, color: .secondary)
                            Text(step.how).font(.callout).foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer()
                        if let (title, action) = step.button {
                            Button(title, action: action)
                        }
                    }
                    .padding(.vertical, 7)
                    if step.id != s.count { Divider() }
                }
            }
            .padding(6)
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 6) {
            Toggle(L("실행할 때 이 창 보기", "Show this window at launch", "启动时显示这个窗口"), isOn: $settings.showGuideOnLaunch)
            Text(L("창을 닫아도 앱은 메뉴바(화면 오른쪽 위 에어팟 아이콘)에서 계속 실행돼요. 아이콘 → '사용 안내 열기'로 다시 볼 수 있어요.", "Closing this window keeps the app running in the menu bar (the AirPods icon at the top right). Choose 'Open Guide…' from the icon to see it again.", "关掉这个窗口后，应用还会在菜单栏（屏幕右上角的 AirPods 图标）继续运行。点图标 →“打开使用指南…”可以再打开。"))
                .font(.caption).foregroundStyle(.secondary)
        }
    }
}

// MARK: - 연습 영역

/// 연습 영역 카운터 (Command Line Tools에는 SwiftUI @State 매크로가 없어서 ObservableObject로 보관)
private final class PracticeModel: ObservableObject {
    static let shared = PracticeModel()
    @Published var left = 0
    @Published var right = 0
    @Published var double = 0
    @Published var flashText = ""
    @Published var flashOn = false
}

private struct PracticePad: View {
    @ObservedObject var state = AppState.shared
    @ObservedObject var settings = Settings.shared
    @ObservedObject var t = Telemetry.shared
    @ObservedObject var m = PracticeModel.shared

    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(L("연습 영역", "Practice Area", "练习区")).font(.headline)
                    Spacer()
                    Button(L("기록 지우기", "Reset", "清空记录")) {
                        m.left = 0; m.right = 0; m.double = 0
                        state.practiced.removeAll()
                        state.voiceUsed = false
                        t.cursorMovedByHead = false
                    }
                    .controlSize(.small)
                }
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(m.flashOn ? Color.accentColor.opacity(0.25) : Color.secondary.opacity(0.08))
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(Color.secondary.opacity(0.3), style: StrokeStyle(lineWidth: 1.5, dash: [6]))
                    ClickCatcher { kind in
                        switch kind {
                        case .left(let count):
                            if count >= 2 { m.double += 1; flash(L("더블 클릭!", "Double click!", "双击！")) } else { m.left += 1; flash(L("왼쪽 클릭!", "Left click!", "左键！")) }
                        case .right:
                            m.right += 1; flash(L("오른쪽 클릭!", "Right click!", "右键！"))
                        }
                    }
                    VStack(spacing: 10) {
                        Text(m.flashText.isEmpty ? L("커서를 여기에 두고 ⌃⌥ , 또는 ⌃⌥ . 를 눌러보세요", "Put the cursor here and press ⌃⌥ , or ⌃⌥ .", "把光标放在这里，按 ⌃⌥ , 或 ⌃⌥ . 试试") : m.flashText)
                            .font(.title2.weight(.semibold))
                        HStack(spacing: 24) {
                            counter(L("왼쪽", "Left", "左键"), m.left)
                            counter(L("오른쪽", "Right", "右键"), m.right)
                            counter(L("더블", "Double", "双击"), m.double)
                        }
                        Text(L("마지막 입력: \(state.lastTrigger?.label ?? "-")", "Last input: \(state.lastTrigger?.label ?? "-")", "上次输入：\(state.lastTrigger?.label ?? "-")"))
                            .font(.callout).foregroundStyle(.secondary)
                    }
                    .allowsHitTesting(false)
                }
                .frame(height: 190)
                Text(L("에어팟 기둥을 1번 / 2번 눌러서도 해보세요 (마우스 모드가 켜져 있어야 해요).", "Try pressing an AirPods stem once or twice too (mouse mode must be on).", "也可以捏耳机柄 1 下 / 2 下试试（需要先开启鼠标模式）。"))
                    .font(.caption).foregroundStyle(.secondary)
            }
            .padding(6)
        }
    }

    private func counter(_ label: String, _ n: Int) -> some View {
        VStack {
            Text("\(n)").font(.system(size: 28, weight: .bold, design: .rounded)).monospacedDigit()
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
    }

    private func flash(_ text: String) {
        m.flashText = text
        withAnimation(.easeOut(duration: 0.1)) { m.flashOn = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            withAnimation(.easeIn(duration: 0.3)) { m.flashOn = false }
        }
    }
}

/// 왼쪽/오른쪽 클릭을 구분해서 받는 뷰
private struct ClickCatcher: NSViewRepresentable {
    enum Kind { case left(Int), right }
    let onClick: (Kind) -> Void

    func makeNSView(context: Context) -> CatcherView {
        let v = CatcherView()
        v.onClick = onClick
        return v
    }

    func updateNSView(_ v: CatcherView, context: Context) { v.onClick = onClick }

    final class CatcherView: NSView {
        var onClick: ((Kind) -> Void)?
        override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
        override func mouseDown(with event: NSEvent) { onClick?(.left(event.clickCount)) }
        override func rightMouseDown(with event: NSEvent) { onClick?(.right) }
    }
}

// MARK: - 조작법

private struct ControlsView: View {
    let controller: AppController
    @ObservedObject var settings = Settings.shared

    private var gestureInfo: [(PodTrigger, String, String)] { [
        (.nod, "arrow.down.circle", L("고개를 빠르게 끄덕였다가 원래대로. 두 번 연속 = 더블클릭.", "Nod quickly and come back. Twice in a row = double-click.", "快速点一下头再回来。连续两次 = 双击。")),
        (.tiltRight, "arrow.turn.right.down", L("오른쪽 귀를 어깨 쪽으로 기울였다가 1.5초 안에 원위치.", "Tilt your right ear toward your shoulder and come back within 1.5 s.", "右耳往肩膀方向歪，1.5 秒内回正。")),
        (.tiltLeft, "arrow.turn.left.down", L("왼쪽 귀를 어깨 쪽으로 기울였다가 원위치.", "Tilt your left ear toward your shoulder and come back.", "左耳往肩膀方向歪，再回正。")),
        (.shake, "arrow.left.and.right", L("고개를 좌우로 빠르게 2~3번 (도리도리).", "Shake your head quickly side to side 2–3 times.", "快速左右摇头 2～3 次。")),
    ] }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                section(L("클릭", "Clicking", "点击")) {
                    infoRow("keyboard", L("⌃⌥ ,  (Control + Option + 쉼표)  →  왼쪽 클릭", "⌃⌥ ,  (Control + Option + Comma)  →  Left click", "⌃⌥ ,（Control + Option + 逗号）→ 左键点击"),
                            L("빠르게 두 번 = 더블클릭. 꾹 누른 채로 고개를 살짝 기울이면 드래그, 떼면 놓아져요.", "Press twice quickly to double-click. Hold and tilt your head slightly to drag; release to drop.", "快速按两下 = 双击。按住并微微转头就是拖动，松手放下。"))
                    infoRow("keyboard", L("⌃⌥ .  (Control + Option + 마침표)  →  오른쪽 클릭", "⌃⌥ .  (Control + Option + Period)  →  Right click", "⌃⌥ .（Control + Option + 句号）→ 右键点击"), nil)
                    infoRow("hand.tap", L("에어팟 기둥 1번 누르기  →  \(settings.action(for: .stemSingle).label)", "Press AirPods stem once  →  \(settings.action(for: .stemSingle).label)", "捏耳机柄 1 下 → \(settings.action(for: .stemSingle).label)"), nil)
                    infoRow("hand.tap", L("에어팟 기둥 2번 누르기  →  \(settings.action(for: .stemDouble).label)", "Press AirPods stem twice  →  \(settings.action(for: .stemDouble).label)", "捏耳机柄 2 下 → \(settings.action(for: .stemDouble).label)"), nil)
                    infoRow("hand.tap", L("에어팟 기둥 3번 누르기  →  \(settings.action(for: .stemTriple).label)", "Press AirPods stem three times  →  \(settings.action(for: .stemTriple).label)", "捏耳机柄 3 下 → \(settings.action(for: .stemTriple).label)"), nil)
                    Text(L("macOS는 왼쪽·오른쪽 에어팟 중 어느 쪽을 눌렀는지 알려주지 않아요. 그래서 누른 횟수로 구분해요. 에어팟이 2번 누르기인지 기다렸다가 신호를 보내서, 1번 누르기는 약간(0.3~0.5초) 늦게 클릭돼요.", "macOS doesn't report which AirPod (left or right) was pressed, so presses are told apart by count. AirPods wait to see whether a second press is coming before sending the signal, so a single press clicks slightly late (0.3–0.5 s).", "macOS 不会告诉我们捏的是左耳还是右耳，所以只能靠次数区分。AirPods 会先等等看有没有第二下再发信号，所以捏 1 下的点击会稍微慢一点（0.3～0.5 秒）。"))
                        .font(.caption).foregroundStyle(.secondary)
                    HStack {
                        Text(settings.captureStem ? L("기둥 누르기 클릭: 켜짐 · 마우스 모드일 때만 동작하고, 꺼지면 음악 재생/정지로 돌아가요.", "Stem clicks: On · only while mouse mode is on; otherwise it's play/pause again.", "捏柄点击：开 · 只在鼠标模式下有效，关掉后恢复成播放/暂停。")
                                                  : L("기둥 누르기 클릭: 꺼짐 · 켜면 마우스 모드일 때 재생/정지 대신 클릭이 돼요.", "Stem clicks: Off · turn on to click instead of play/pause while in mouse mode.", "捏柄点击：关 · 打开后，鼠标模式下捏耳机柄就是点击，而不是播放/暂停。"))
                            .font(.caption).foregroundStyle(.secondary)
                        Spacer()
                        Toggle(L("사용", "Enabled", "启用"), isOn: Binding(get: { settings.captureStem }, set: { controller.setStemCapture($0) }))
                            .toggleStyle(.switch)
                    }
                }

                section(L("커서 이동", "Moving the Cursor", "移动光标")) {
                    infoRow("move.3d", L("고개를 살짝 돌리고 있기 (조이스틱)", "Keep your head slightly turned (joystick)", "头微微偏向一边并保持（摇杆模式）"),
                            L("정면이 멈춤이에요. 살짝 벗어나 있으면 천천히, 많이 벗어나면 빠르게 계속 이동하고, 정면으로 돌아오면 멈춰요. 4° 이내는 움직이지 않아요.", "Facing forward means stop. Turn a little to move slowly, more to move faster; face forward again to stop. Nothing moves within 4°.", "正前方 = 停。稍微偏一点就慢慢走，偏得多就走得快；转回正前方就停。4° 以内不会动。"))
                    infoRow("keyboard", L("⌃⌥ /  →  지금 고개 위치를 멈춤으로", "⌃⌥ /  →  Make the current head position the rest point", "⌃⌥ / → 把当前头部位置设为静止点"),
                            L("자세를 바꿔서 정면이 어긋났을 때 한 번 누르세요. 설정에서 '누르고 있을 때만 이동'을 켜면 키를 누르는 동안만 움직여요.", "Press it once after changing posture. Turn on 'Move only while holding' in Settings to move only while the key is held.", "换了坐姿后按一下。在设置里打开“只在按住时移动”，就只有按着键的时候才会动。"))
                    infoRow("scope", L("⌃⌥R  →  정면 기준 + 커서 정중앙", "⌃⌥R  →  Reset forward + center the cursor", "⌃⌥R → 重设正前方 + 光标居中"),
                            L("노트북 정면을 보고 누르세요. 마우스 모드를 켤 때도 커서가 정중앙에서 시작해요.", "Face your laptop and press it. Turning on mouse mode also starts the cursor at the center.", "正对电脑屏幕时按。开启鼠标模式时光标也会从正中央开始。"))
                    infoRow("move.3d", L("다른 이동 방식", "Other movement modes", "其他移动方式"),
                            settings.joystickMode
                                ? L("설정 탭 → 커서에서 '키 없이 항상 조이스틱', 절대 모드, 상대 모드로 바꿀 수 있어요.", "In Settings → Cursor you can switch to hold-key joystick, absolute, or relative mode.", "在 设置 → 光标 里可以换成“按住键才动的摇杆”、绝对模式或相对模式。")
                                : settings.absoluteMode
                                ? L("절대 모드: 정면 = 화면 중앙, 고개 방향이 곧 커서 위치예요. 끝을 넘어 더 돌리면 기준이 따라와요. 어긋나면 정면을 보고 ⌃⌥R.", "Absolute mode: forward = screen center, and where your head points is where the cursor goes. Turning past the edge drags the reference along. If it drifts, face forward and press ⌃⌥R.", "绝对模式：正前方 = 屏幕中央，头朝哪里光标就在哪里。转过屏幕边缘时基准会跟着走。偏了就正对屏幕按 ⌃⌥R。")
                                : L("상대 모드: 움직인 만큼 이동해요. 천천히 = 정밀하게, 빠르게 = 멀리. 어긋나면 ⌃⌥R.", "Relative mode: the cursor moves as much as you move. Slow = precise, fast = far. If it drifts, press ⌃⌥R.", "相对模式：头动多少光标就动多少。慢 = 精细，快 = 走得远。偏了就按 ⌃⌥R。"))
                    infoRow("dial.medium", L("고개를 너무 많이 움직여야 할 때", "If you have to move your head too much", "如果头要转很大幅度"),
                            L("설정 탭 → 커서에서 절대 모드의 위아래/좌우 범위를 줄이세요. 작을수록 조금만 움직여도 끝까지 가요.", "In Settings → Cursor, lower the absolute mode's horizontal/vertical range. Smaller values reach the edge with less movement.", "在 设置 → 光标 里把绝对模式的上下/左右范围调小。数值越小，头稍微动一下就能到屏幕边。"))
                    infoRow("arrow.up.and.down", L("스크롤 모드 (⌃⌥S)", "Scroll mode (⌃⌥S)", "滚动模式（⌃⌥S）"),
                            L("켜면 고개 위아래가 스크롤이 돼요. 긴 코드나 문서 읽을 때 좋아요.", "Moving your head up/down scrolls. Great for reading long code or documents.", "开启后上下点头就是滚动，看长代码或长文档很方便。"))
                    infoRow("hand.draw", L("드래그 고정 (⌃⌥D)", "Drag lock (⌃⌥D)", "拖动锁定（⌃⌥D）"),
                            L("키를 계속 누르고 있기 힘들 때. 한 번 누르면 버튼이 눌린 상태가 되고, 고개로 옮긴 뒤 다시 ⌃⌥D 나 ⌃⌥ , 로 놓아요.", "For when holding a key is tiring. Press once to hold the button down, move with your head, then press ⌃⌥D or ⌃⌥ , to release.", "一直按着键太累时用。按一下就相当于按住鼠标，用头移过去，再按 ⌃⌥D 或 ⌃⌥ , 松开。"))
                }

                section(L("음성으로 코딩하기 (Claude Code · Codex)", "Coding by Voice (Claude Code · Codex)", "用语音写代码（Claude Code · Codex）")) {
                    infoRow("1.circle", L("터미널에서 claude 또는 codex 실행", "Run claude or codex in Terminal", "在终端里运行 claude 或 codex"), nil)
                    infoRow("2.circle", L("⌃⌥V (또는 기둥 3번) → 말하기", "⌃⌥V (or stem ×3) → speak", "⌃⌥V（或捏 3 下）→ 开始说话"), L("화면 아래에 듣고 있는 내용이 실시간으로 보여요. ⌃⌥V 를 꾹 누르고 말하면 손을 떼는 순간 입력돼요.", "What you say shows up live at the bottom of the screen. Hold ⌃⌥V while speaking and it's typed when you let go.", "屏幕下方会实时显示识别到的内容。按住 ⌃⌥V 说话，松手就输入。"))
                    infoRow("3.circle", L("다시 ⌃⌥V (또는 기둥 3번) → 창에 입력됨", "⌃⌥V (or stem ×3) again → typed into the window", "再按 ⌃⌥V（或捏 3 下）→ 输入到窗口"),
                            settings.autoEnter ? L("Enter 자동이 켜져 있어서 바로 전송돼요.", "Auto Enter is on, so it's sent right away.", "已开启自动回车，会直接发送。") : L("Enter 자동이 꺼져 있어요. 확인 후 \"엔터\" 라고 말하거나 Enter 를 눌러 전송하세요.", "Auto Enter is off. Check the text, then say \"enter\" or press Enter to send.", "自动回车已关闭。确认文字后说“发送”或按回车键发送。"))
                    infoRow("text.bubble", L("음성 명령", "Voice commands", "语音命令"), L("\"엔터\" / \"전송\" → Enter,  \"취소\" → Esc", "\"enter\" / \"send\" → Enter,  \"cancel\" → Esc", "“发送”/“回车” → 回车键，“取消” → Esc"))
                    infoRow("mic", L("마이크 선택", "Choosing a microphone", "选择麦克风"), L("macOS 기본 입력 장치를 써요. 제어 센터 → 사운드에서 입력을 에어팟으로 고르세요.", "PodMouse uses the macOS default input. Pick your AirPods as the input in Control Center → Sound.", "PodMouse 使用 macOS 默认输入设备。在 控制中心 → 声音 里把输入选成 AirPods。"))
                }

                section(L("머리 제스처 (선택)", "Head Gestures (optional)", "头部手势（可选）")) {
                    ForEach(gestureInfo, id: \.0) { trig, icon, how in
                        infoRow(icon, "\(trig.label)  →  \(settings.action(for: trig).label)", how)
                    }
                    Text(L("고개로 클릭하는 건 기본으로 꺼져 있어요. 원하면 설정 탭에서 동작을 연결하세요. 제스처 전체는 ⌃⌥G 로 켜고 끌 수 있어요.", "Clicking by head gesture is off by default. Assign actions in the Settings tab if you want them. Turn all gestures on/off with ⌃⌥G.", "用头部动作点击默认是关闭的，需要的话在设置里给手势分配动作。按 ⌃⌥G 可以整体开关手势。"))
                        .font(.caption).foregroundStyle(.secondary)
                }

                section(L("단축키  (⌃ Control + ⌥ Option)", "Shortcuts  (⌃ Control + ⌥ Option)", "快捷键（⌃ Control + ⌥ Option）")) {
                    Grid(alignment: .leading, horizontalSpacing: 18, verticalSpacing: 6) {
                        ForEach(controller.hotKeyList, id: \.0) { key, title in
                            GridRow {
                                Text(key).font(.system(.body, design: .monospaced).weight(.semibold))
                                    .padding(.horizontal, 8).padding(.vertical, 2)
                                    .background(RoundedRectangle(cornerRadius: 5).fill(Color.secondary.opacity(0.15)))
                                Text(title)
                            }
                        }
                    }
                }

                section(L("문제가 생기면", "Troubleshooting", "遇到问题")) {
                    infoRow("exclamationmark.triangle", L("제스처가 멋대로 실행돼요", "Gestures trigger by accident", "手势老是误触发"), L("⌃⌥G 로 제스처를 끄고 단축키만 쓰거나, 설정 탭에서 인식 기준을 높이세요.", "Turn gestures off with ⌃⌥G and use shortcuts only, or raise the thresholds in the Settings tab.", "按 ⌃⌥G 关掉手势只用快捷键，或在设置里把识别阈值调高。"))
                    infoRow("arrow.triangle.2.circlepath", L("커서가 계속 한쪽으로 흘러요", "The cursor keeps drifting", "光标一直往一边飘"), L("⌃⌥R 로 재설정하고, 설정 탭에서 데드존을 올리세요.", "Reset with ⌃⌥R and raise the dead zone in the Settings tab.", "按 ⌃⌥R 重设，再在设置里把死区调大。"))
                    infoRow("arrow.left.arrow.right", L("방향이 반대예요", "Directions are reversed", "方向是反的"), L("설정 탭 → 좌우/위아래 반전, 갸웃 좌우 반전.", "Settings tab → Invert horizontal/vertical, Invert tilt.", "设置 → 左右/上下反转、歪头反转。"))
                    infoRow("cursorarrow.slash", L("커서가 아예 안 움직여요", "The cursor doesn't move at all", "光标完全不动"), L("시작하기 탭의 체크리스트 1~3번을 확인하세요.", "Check steps 1–3 in the Get Started tab.", "检查“开始使用”页的第 1～3 步。"))
                }
            }
            .padding(24)
        }
    }

    private func section<C: View>(_ title: String, @ViewBuilder _ content: () -> C) -> some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 10) {
                Text(title).font(.headline)
                content()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(6)
        }
    }

    private func infoRow(_ icon: String, _ title: String, _ detail: String?) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon).font(.title3).foregroundStyle(.tint).frame(width: 26)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.body.weight(.semibold))
                if let detail {
                    Text(detail).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}
