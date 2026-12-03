import SwiftUI
import CoreMotion

struct SettingsView: View {
    let controller: AppController
    @ObservedObject var settings = Settings.shared
    @ObservedObject var state = AppState.shared
    @ObservedObject var t = Telemetry.shared

    var body: some View {
        Form {
            Section(L("일반", "General", "通用")) {
                Picker(L("앱 언어", "App language", "界面语言"), selection: Binding(get: { settings.language }, set: { settings.setLanguage($0) })) {
                    Text("English").tag("en")
                    Text("한국어").tag("ko")
                    Text("简体中文").tag("zh")
                    Text(L("시스템 설정 따르기", "Same as system", "跟随系统")).tag("system")
                }
            }

            Section(L("상태", "Status", "状态")) {
                row(L("에어팟 헤드 트래킹", "AirPods head tracking", "AirPods 头部追踪"), ok: t.connected && t.receiving,
                    detail: t.receiving ? String(format: L("수신 중 %.0fHz", "Receiving %.0f Hz", "接收中 %.0f Hz"), t.updateHz) : L("귀에 착용하면 연결돼요", "Connects when you wear them", "戴上耳机后自动连接"))
                row(L("동작 및 피트니스 권한", "Motion & Fitness access", "“运动与健身”权限"), ok: CMHeadphoneMotionManager.authorizationStatus() == .authorized,
                    detail: authText(CMHeadphoneMotionManager.authorizationStatus()))
                HStack {
                    row(L("손쉬운 사용 권한 (마우스 제어)", "Accessibility access (mouse control)", "“辅助功能”权限（控制鼠标）"), ok: state.accessibilityOK, detail: state.accessibilityOK ? L("허용됨", "Allowed", "已允许") : L("필요", "Required", "需要开启"))
                    if !state.accessibilityOK {
                        Button(L("열기", "Open", "打开")) {
                            controller.checkAccessibility(prompt: true)
                            NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
                        }
                    }
                }
                HStack {
                    Toggle(L("마우스 모드", "Mouse mode", "鼠标模式"), isOn: Binding(get: { state.mouseEnabled }, set: { controller.setMouse($0) }))
                    Spacer()
                    Button(L("기준 자세 재설정", "Reset Reference Pose", "重设基准姿势")) { controller.recenter() }
                }
            }

            Section(L("실시간 센서 (보정용)", "Live Sensors (for calibration)", "实时传感器（校准用）")) {
                Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 4) {
                    GridRow { Text(L("좌우 회전 yaw", "Turn (yaw)", "左右转（yaw）")); mono(t.yaw, "°"); Text(L("속도", "Rate", "速度")); mono(t.yawRate, "°/s") }
                    GridRow { Text(L("위아래 pitch", "Up/down (pitch)", "上下点（pitch）")); mono(t.pitch, "°"); Text(L("속도", "Rate", "速度")); mono(t.pitchRate, "°/s") }
                    GridRow { Text(L("갸웃 roll", "Tilt (roll)", "歪头（roll）")); mono(t.roll, "°"); Text(L("기준 대비", "vs. reference", "相对基准")); mono(t.rollDev, "°") }
                    GridRow {
                        Text(L("중력 벡터", "Gravity vector", "重力向量"))
                        Text(String(format: "%.2f, %.2f, %.2f", t.gravity.x, t.gravity.y, t.gravity.z))
                            .font(.system(.body, design: .monospaced)).gridCellColumns(3)
                    }
                }
                LabeledContent(L("마지막 인식 제스처", "Last recognized gesture", "最近识别的手势")) { Text(t.lastGesture).bold() }
                Text(L("까딱/갸웃을 해보면서 위 값과 '마지막 인식 제스처'를 보고 아래 기준값을 맞추세요. 끄덕일 때 pitch 속도가 기준값을 넘어야 인식돼요.", "Nod and tilt while watching these values and 'Last recognized gesture', then tune the thresholds below. A nod is recognized when the pitch rate goes over the threshold.", "边点头、歪头边看上面的数值和“最近识别的手势”，再调下面的阈值。点头时 pitch 速度超过阈值才会被识别。"))
                    .font(.caption).foregroundStyle(.secondary)
            }

            Section(L("커서", "Cursor", "光标")) {
                Picker(L("이동 방식", "Movement", "移动方式"), selection: $settings.cursorMode) {
                    Text(L("조이스틱 (살짝 기울이고 있으면 계속 이동) · 추천", "Joystick (keeps moving while you're tilted) · Recommended", "摇杆（头偏着就一直走）· 推荐")).tag("joystick")
                    Text(L("절대 (고개 방향 = 화면 위치)", "Absolute (head direction = screen position)", "绝对（头朝向 = 屏幕位置）")).tag("absolute")
                    Text(L("상대 (움직인 만큼, 트랙패드처럼)", "Relative (moves as much as you move, like a trackpad)", "相对（动多少走多少，像触控板）")).tag("relative")
                }
                .pickerStyle(.radioGroup)
                if settings.joystickMode {
                    Toggle(L("⌃⌥ / 를 누르고 있을 때만 이동 (끄면 항상 이동)", "Move only while holding ⌃⌥ / (off = always move)", "只在按住 ⌃⌥ / 时移动（关闭 = 一直移动）"), isOn: $settings.joyRequiresKey)
                    slider(L("최고 속도 (px/초)", "Max speed (px/s)", "最高速度（像素/秒）"), $settings.joyMaxSpeed, 300...4000, "%.0f")
                    slider(L("멈춤 범위 (이만큼은 기울여도 안 움직임)", "Rest zone (no movement within this tilt)", "静止范围（偏这么多以内不动）"), $settings.joyDeadzone, 0.5...10, "%.1f°")
                    slider(L("최고 속도가 되는 기울기", "Tilt for max speed", "达到最高速度的偏转角"), $settings.joyRange, 4...30, "%.0f°")
                    slider(L("위아래 증폭", "Vertical boost", "上下放大"), $settings.verticalBoost, 1...3, "%.1f×")
                    Text(settings.joyRequiresKey
                         ? L("⌃⌥ / 를 누르는 순간의 고개 위치가 '멈춤'이에요. 누른 채로 고개를 살짝 기울이면 그쪽으로 계속 가고, 많이 기울일수록 빨라져요. 떼면 그 자리에 멈춰요.", "Your head position when you press ⌃⌥ / is the rest point. Hold it and tilt slightly to keep moving that way — the more you tilt, the faster. Release to stop in place.", "按下 ⌃⌥ / 那一刻的头部位置就是静止点。按住并微微偏头就一直往那边走，偏得越多越快。松手就停在原地。")
                         : L("정면(⌃⌥R 로 맞춘 방향)이 '멈춤'이에요. 거기서 살짝 벗어나 있으면 그쪽으로 계속 가고, 많이 벗어날수록 빨라요. 클릭할 땐 정면으로 돌아오세요. 멈춤 위치가 어긋나면 편한 자세에서 ⌃⌥ / 를 한 번 누르세요.", "Forward (set with ⌃⌥R) is the rest point. Turn slightly away to keep moving that way — the further, the faster. Face forward again to click. If the rest point drifts, press ⌃⌥ / once in a comfortable pose.", "正前方（用 ⌃⌥R 设定）就是静止点。稍微偏开就一直往那边走，偏得越多越快。要点击时转回正前方。静止点偏了就在舒服的姿势下按一下 ⌃⌥ /。"))
                        .font(.caption).foregroundStyle(.secondary)
                } else if settings.absoluteMode {
                    slider(L("좌우 범위 (화면 끝까지 몇 도)", "Horizontal range (degrees to screen edge)", "左右范围（转多少度到屏幕边）"), $settings.yawRange, 8...45, "%.0f°")
                    slider(L("위아래 범위 (화면 끝까지 몇 도)", "Vertical range (degrees to screen edge)", "上下范围（转多少度到屏幕边）"), $settings.pitchRange, 5...30, "%.0f°")
                    Text(L("정면을 보면 화면 중앙이에요. 범위를 줄이면 고개를 조금만 움직여도 화면 끝에 닿아요. 화면 끝을 넘어 더 돌리면 기준이 따라와서, 돌아올 때 바로 반응해요. 트랙패드로 옮기면 그 위치가 새 기준이 돼요.", "Looking forward puts the cursor at screen center. A smaller range reaches the edge with less head movement. Turning past the edge drags the reference along, so it responds right away on the way back. Moving the cursor with the trackpad makes that the new reference.", "看正前方时光标在屏幕中央。范围越小，头稍动一下就到屏幕边。转过屏幕边缘时基准会跟着走，所以往回转马上有反应。用触控板挪过光标后，那里就是新的基准。"))
                        .font(.caption).foregroundStyle(.secondary)
                } else {
                    slider(L("감도 (px/도)", "Sensitivity (px/°)", "灵敏度（像素/度）"), $settings.sensitivity, 4...80, "%.0f")
                    slider(L("가속", "Acceleration", "加速"), $settings.acceleration, 0...4, "%.1f")
                    slider(L("데드존 (도/초, 떨림 무시)", "Dead zone (°/s, ignores jitter)", "死区（度/秒，忽略抖动）"), $settings.deadzone, 0...20, "%.1f")
                }
                slider(L("부드럽게", "Smoothing", "平滑"), $settings.smoothing, 0...0.9, "%.2f")
                slider(L("스크롤 속도", "Scroll speed", "滚动速度"), $settings.scrollSpeed, 1...30, "%.0f")
                Toggle(L("좌우 반전", "Invert horizontal", "左右反转"), isOn: $settings.invertX)
                Toggle(L("위아래 반전", "Invert vertical", "上下反转"), isOn: $settings.invertY)
            }

            Section(L("머리 제스처", "Head Gestures", "头部手势")) {
                Toggle(L("제스처 사용 (⌃⌥G)", "Use gestures (⌃⌥G)", "使用手势（⌃⌥G）"), isOn: $settings.gesturesEnabled)
                slider(L("까딱 인식 속도 (°/s, 높을수록 둔감)", "Nod threshold (°/s, higher = less sensitive)", "点头阈值（度/秒，越高越不灵敏）"), $settings.nodThreshold, 50...300, "%.0f")
                slider(L("갸웃 인식 각도 (°)", "Tilt threshold (°)", "歪头阈值（度）"), $settings.tiltAngle, 8...40, "%.0f")
                slider(L("도리도리 인식 속도 (°/s)", "Shake threshold (°/s)", "摇头阈值（度/秒）"), $settings.shakeThreshold, 60...350, "%.0f")
                Toggle(L("갸웃 좌우 반전 (오른쪽/왼쪽이 반대로 인식될 때)", "Invert tilt (if left/right are detected backwards)", "歪头左右反转（左右识别反了时打开）"), isOn: $settings.invertTilt)
                ForEach(PodTrigger.allCases.filter(\.isHeadGesture)) { trig in actionPicker(trig) }
                Text(L("마우스 모드가 꺼져 있을 땐 '마우스 모드 켜기'와 '음성 입력'에 연결된 제스처만 동작해요.", "While mouse mode is off, only gestures assigned to 'Toggle mouse mode' and voice input work.", "鼠标模式关闭时，只有分配给“开关鼠标模式”和语音输入的手势有效。"))
                    .font(.caption).foregroundStyle(.secondary)
            }

            Section(L("에어팟 기둥 누르기", "AirPods Stem Presses", "捏耳机柄")) {
                Toggle(L("기둥 누르기 사용 (마우스 모드일 때만 재생/정지 대신 아래 동작 실행)", "Use stem presses (in mouse mode, run the actions below instead of play/pause)", "使用捏柄（鼠标模式下执行下面的动作，代替播放/暂停）"),
                       isOn: Binding(get: { settings.captureStem }, set: { controller.setStemCapture($0) }))
                ForEach(PodTrigger.allCases.filter { !$0.isHeadGesture }) { trig in actionPicker(trig) }
            }

            Section(L("음성 입력 (Claude Code · Codex 등)", "Voice Input (Claude Code, Codex, etc.)", "语音输入（Claude Code、Codex 等）")) {
                Picker(L("인식 언어", "Recognition language", "识别语言"), selection: $settings.voiceLocale) {
                    Text("한국어").tag("ko-KR")
                    Text("English (US)").tag("en-US")
                    Text("日本語").tag("ja-JP")
                    Text("中文（普通话）").tag("zh-CN")
                }
                Toggle(L("입력 후 Enter 자동으로 누르기 (바로 전송)", "Press Enter automatically after input (send right away)", "输入后自动按回车（直接发送）"), isOn: $settings.autoEnter)
                LabeledContent(L("입력 대상", "Target", "输入目标")) {
                    Text(settings.voiceTargetBundleID.isEmpty ? L("현재 포커스된 창", "Currently focused window", "当前聚焦的窗口") : settings.voiceTargetBundleID)
                }
                Text(L("메뉴바 → 음성 입력 대상에서 터미널 앱을 고르면, 다른 창을 보고 있어도 그 앱으로 보내요. \"엔터\" / \"전송\" 이라고만 말하면 Enter, \"취소\" 는 Esc 를 눌러요.", "Pick your terminal app in menu bar → Voice Input Target to send text there even while another window is in front. Say just \"enter\" / \"send\" to press Enter, or \"cancel\" for Esc.", "在 菜单栏 → 语音输入目标 里选好终端应用，即使在看别的窗口也会发到那里。只说“发送”/“回车”就按回车，说“取消”就按 Esc。"))
                    .font(.caption).foregroundStyle(.secondary)
            }

            Section(L("단축키", "Shortcuts", "快捷键")) {
                ForEach(controller.hotKeyList, id: \.0) { key, title in
                    LabeledContent(title) { Text(key).font(.system(.body, design: .monospaced)) }
                }
            }

            Section {
                Toggle(L("화면 알림 표시", "Show on-screen notifications", "显示屏幕提示"), isOn: $settings.showHUD)
                Button(L("커서/제스처 설정 기본값으로", "Reset Cursor & Gesture Settings", "恢复光标和手势的默认设置")) { settings.resetToDefaults() }
            }
        }
        .formStyle(.grouped)
        .frame(minWidth: 560, minHeight: 600)
    }

    private func row(_ title: String, ok: Bool, detail: String) -> some View {
        LabeledContent {
            Text(detail).foregroundStyle(ok ? .green : .orange)
        } label: {
            Label(title, systemImage: ok ? "checkmark.circle.fill" : "exclamationmark.circle")
        }
    }

    private func authText(_ s: CMAuthorizationStatus) -> String {
        switch s {
        case .authorized: return L("허용됨", "Allowed", "已允许")
        case .denied: return L("거부됨 → 시스템 설정에서 허용", "Denied → allow it in System Settings", "已拒绝 → 去系统设置里允许")
        case .restricted: return L("제한됨", "Restricted", "受限制")
        default: return L("에어팟 착용 시 물어봐요", "Asked when you put AirPods in", "戴上 AirPods 时会询问")
        }
    }

    private func mono(_ v: Double, _ unit: String) -> some View {
        Text(String(format: "%7.1f%@", v, unit)).font(.system(.body, design: .monospaced))
    }

    private func slider(_ title: String, _ value: Binding<Double>, _ range: ClosedRange<Double>, _ fmt: String) -> some View {
        LabeledContent(title) {
            HStack {
                Slider(value: value, in: range).frame(width: 220)
                Text(String(format: fmt, value.wrappedValue)).monospacedDigit().frame(width: 44, alignment: .trailing)
            }
        }
    }

    private func actionPicker(_ trig: PodTrigger) -> some View {
        Picker(trig.label, selection: Binding(get: { settings.action(for: trig) }, set: { settings.setAction($0, for: trig) })) {
            ForEach(PodAction.allCases) { a in Text(a.label).tag(a) }
        }
    }
}
