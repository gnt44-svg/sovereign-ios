import SwiftUI
import UIKit

private let accent = Color(red: 0.12, green: 0.38, blue: 0.58)
private func fmt(_ x: Double, digits: Int = 1) -> String { x.formatted(.number.precision(.fractionLength(digits))) }
private func won(_ x: Double) -> String { x.formatted(.number.precision(.fractionLength(0))) + " 원" }

@main struct SovereignApp: App {
    var body: some Scene { WindowGroup { HomeView().tint(accent) } }
}
struct ToolRow: View {
    let icon: String; let name: String; let detail: String
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon).font(.title2).foregroundStyle(accent).frame(width: 46, height: 46).background(accent.opacity(0.09), in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 4) { Text(name).font(.headline); Text(detail).font(.caption).foregroundStyle(.secondary) }
            Spacer()
        }.padding(.vertical, 6)
    }
}
struct HomeView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("S O V E R E I G N").font(.system(size: 24, weight: .semibold, design: .monospaced)).foregroundStyle(.white)
                        Text("FIELD & LIFE / PERSONAL TOOLKIT").font(.caption2.monospaced()).foregroundStyle(.white.opacity(0.75))
                        Divider().overlay(.white.opacity(0.3))
                        Label("기기 내 연산 · 서버 연결 불필요", systemImage: "iphone").font(.caption).foregroundStyle(.white)
                    }.padding(20).frame(maxWidth: .infinity, alignment: .leading).background(Color(red: 0.07, green: 0.15, blue: 0.23), in: RoundedRectangle(cornerRadius: 18)).listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
                }
                Section("현장") {
                    NavigationLink { HeatView() } label: { ToolRow(icon:"thermometer.sun", name:"THERMO SAFETY", detail:"체감온도 · WBGT") }
                    NavigationLink { UnitsView() } label: { ToolRow(icon:"wrench.and.screwdriver", name:"공학 계산", detail:"압력 · 길이 · 체적 · 유량") }
                }
                Section("개인") {
                    NavigationLink { TrainingView() } label: { ToolRow(icon:"dumbbell", name:"TRAINING", detail:"1RM · 세트 볼륨 · 운동 기록") }
                    NavigationLink { LoanView() } label: { ToolRow(icon:"chart.line.uptrend.xyaxis", name:"FINANCE", detail:"대출 원리금 · 총 이자") }
                    NavigationLink { NotesView() } label: { ToolRow(icon:"checklist", name:"WORK & STUDY", detail:"개인 메모 · 할 일") }
                }
                Section { Text("v0.1.0 · 개인용 시험판\n공식 안전관리 시스템을 대체하지 않습니다.").font(.caption).foregroundStyle(.secondary) }
            }.navigationTitle("나의 도구함").navigationBarTitleDisplayMode(.inline)
        }
    }
}
struct NumField: View {
    let title: String; let unit: String; @Binding var value: String
    var body: some View { HStack { Text(title); Spacer(); TextField("입력", text:$value).multilineTextAlignment(.trailing).keyboardType(.numbersAndPunctuation).frame(minWidth: 70); Text(unit).foregroundStyle(.secondary).font(.caption) } }
}
struct Metric: View {
    let title: String; let value: String; var color: Color = accent
    var body: some View { VStack(alignment:.leading, spacing:8) { Text(title).font(.caption).foregroundStyle(.secondary); Text(value).font(.system(size:32, weight:.bold, design:.rounded)).monospacedDigit().foregroundStyle(color).minimumScaleFactor(0.5) }.frame(maxWidth:.infinity, alignment:.leading).padding(.vertical,8) }
}
struct HeatView: View {
    @State private var mode = 0; @State private var t = ""; @State private var h = ""; @State private var wet = ""; @State private var globe = ""; @State private var dry = ""; @State private var sun = false
    var heat: Double? { guard let a = Calc.number(t), let b = Calc.number(h) else { return nil }; return Calc.heat(a,b) }
    var wbgt: Double? { guard let w = Calc.number(wet), let g = Calc.number(globe) else { return nil }; return Calc.wbgt(wet:w,globe:g,dry:Calc.number(dry),sun:sun) }
    func levelColor(_ at: Double) -> Color { at >= 38 ? .red : at >= 35 ? .orange : at >= 33 ? .yellow : accent }
    var body: some View {
        Form {
            Picker("계산 방식", selection:$mode) { Text("체감온도").tag(0); Text("WBGT").tag(1) }.pickerStyle(.segmented)
            if mode == 0 {
                Section("측정값") { NumField(title:"기온",unit:"℃",value:$t); NumField(title:"상대습도",unit:"%",value:$h) }
                Section("결과") { if let at = heat { Metric(title:"추정 체감온도",value:fmt(at)+" ℃",color:levelColor(at)); Text(Calc.heatLevel(at)).font(.headline).foregroundStyle(levelColor(at)) } else { Text("기온 20~50℃, 습도 5~99%의 값을 입력하세요.").foregroundStyle(.secondary) } }
                Section("참고 분류") { Text("31℃ 관심 · 33℃ 주의 · 35℃ 경고 · 38℃ 위험"); Text("기존 THERMO SAFETY 산식 기반 추정값. 습도 100%와 범위 밖은 이 시험판에서 계산하지 않습니다.").font(.caption) }
            } else {
                Section("실측 온도") { Toggle("직사광선 있음",isOn:$sun); NumField(title:"자연습구온도",unit:"℃",value:$wet); NumField(title:"흑구온도",unit:"℃",value:$globe); if sun { NumField(title:"건구온도",unit:"℃",value:$dry) } }
                Section("결과") { if let w = wbgt { Metric(title:"WBGT",value:fmt(w)+" ℃") } else { Text("필요한 실측 온도를 입력하세요.").foregroundStyle(.secondary) }; Text(sun ? "0.7 × 자연습구 + 0.2 × 흑구 + 0.1 × 건구" : "0.7 × 자연습구 + 0.3 × 흑구").font(.caption) }
            }
            Section("사용 한계") { Text("체감온도는 복사열·작업강도·보호구를 반영한 안전 판정이 아닙니다. WBGT는 전용 계측기의 실제 자연습구·흑구 측정값을 사용하세요. 사내 표준과 현장 안전조치가 우선입니다.").font(.caption).foregroundStyle(.secondary) }
        }.navigationTitle("THERMO SAFETY").scrollDismissesKeyboard(.interactively)
    }
}
struct Lift: Codable, Identifiable { var id = UUID(); let name: String; let kg: Double; let reps: Int; let sets: Int; let date: Date }
struct TrainingView: View {
    @State private var name = ""; @State private var kg = ""; @State private var reps = ""; @State private var sets = "1"
    @AppStorage("lifts.v1") private var stored = Data()
    var records: [Lift] { (try? JSONDecoder().decode([Lift].self, from:stored)) ?? [] }
    var input: (Double, Int, Int)? { guard let w = Calc.number(kg), w > 0, w <= 10000, let r = Int(reps), (1...1000).contains(r), let s = Int(sets), (1...1000).contains(s) else { return nil }; return (w,r,s) }
    func save(_ list:[Lift]) { if let data = try? JSONEncoder().encode(list) { stored = data } }
    var body: some View {
        Form {
            Section("운동 입력") { TextField("운동명 (예: 스쿼트)",text:$name); NumField(title:"중량",unit:"kg",value:$kg); NumField(title:"반복",unit:"회",value:$reps); NumField(title:"세트",unit:"세트",value:$sets) }
            Section("결과") { if let (w,r,s) = input { if let rm = Calc.oneRM(w,r) { Metric(title:"추정 1RM · Epley",value:fmt(rm)+" kg") } else { Text("1RM 추정은 1~15회에만 제공") }; Metric(title:"총 볼륨",value:fmt(w * Double(r*s),digits:0)+" kg") } else { Text("유효한 중량·반복·세트를 입력하세요.").foregroundStyle(.secondary) } }
            Button("운동 기록 저장") { if let (w,r,s) = input { save([Lift(name:name.trimmingCharacters(in:.whitespacesAndNewlines),kg:w,reps:r,sets:s,date:Date())]+records) } }.disabled(input == nil || name.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty)
            Section("기기 내 기록") { if records.isEmpty { Text("저장된 운동이 없습니다.").foregroundStyle(.secondary) }; ForEach(records) { item in VStack(alignment:.leading,spacing:4) { Text(item.name).font(.headline); Text("\(fmt(item.kg)) kg × \(item.reps)회 × \(item.sets)세트"); Text(item.date.formatted(date:.abbreviated,time:.shortened)).font(.caption).foregroundStyle(.secondary) } }.onDelete { indexes in var list = records; list.remove(atOffsets:indexes); save(list) } }
            Section { Text("1RM은 추정치이며 실제 최대중량을 보장하지 않습니다. 기록은 앱의 로컬 저장소에 보관됩니다.").font(.caption).foregroundStyle(.secondary) }
        }.navigationTitle("TRAINING").scrollDismissesKeyboard(.interactively)
    }
}
struct LoanView: View {
    @State private var amount = ""; @State private var rate = ""; @State private var months = ""
    var result: (monthly:Double,interest:Double)? { guard let a = Calc.number(amount), a <= 1000000, let r = Calc.number(rate), let m = Int(months) else { return nil }; return Calc.loan(principal:a*10000,annual:r,months:m) }
    var body: some View {
        Form { Section("원리금균등상환") { NumField(title:"대출 원금",unit:"만원",value:$amount); NumField(title:"연 이율",unit:"%",value:$rate); NumField(title:"상환 기간",unit:"개월",value:$months) }; Section("예상 상환액") { if let x = result { Metric(title:"월 상환액",value:won(x.monthly)); Metric(title:"총 이자",value:won(x.interest)); if let a = Calc.number(amount) { Metric(title:"총 상환액",value:won(a*10000+x.interest)) } } else { Text("원금·금리·기간(1~600개월)을 입력하세요.").foregroundStyle(.secondary) } }; Section { Text("고정금리, 월말 납부, 거치기간 없음 가정. 수수료·세금·일할 계산 제외. 실제 은행 상환액과 차이가 있을 수 있습니다.").font(.caption).foregroundStyle(.secondary) } }.navigationTitle("FINANCE").scrollDismissesKeyboard(.interactively)
    }
}
struct UnitSpec: Identifiable { let id: String; let units: [String]; let factors: [Double] }
struct UnitsView: View {
    let specs = [UnitSpec(id:"압력",units:["Pa","kPa","MPa","bar","psi","kgf/cm²"],factors:[1,1000,1e6,1e5,6894.757293168,98066.5]),UnitSpec(id:"길이",units:["mm","cm","m","inch"],factors:[0.001,0.01,1,0.0254]),UnitSpec(id:"체적",units:["mL","L","m³"],factors:[0.001,1,1000]),UnitSpec(id:"유량",units:["L/min","L/s","m³/h"],factors:[1,60,1000/60.0])]
    @State private var category = 0; @State private var from = 0; @State private var to = 1; @State private var amount = ""
    var spec: UnitSpec { specs[category] }
    var body: some View { Form { Section("단위") { Picker("종류",selection:$category) { ForEach(specs.indices,id:\.self) { i in Text(specs[i].id).tag(i) } }.onChange(of:category) { _ in from = 0; to = 1 }; Picker("입력 단위",selection:$from) { ForEach(spec.units.indices,id:\.self) { i in Text(spec.units[i]).tag(i) } }; Picker("변환 단위",selection:$to) { ForEach(spec.units.indices,id:\.self) { i in Text(spec.units[i]).tag(i) } }; NumField(title:"값",unit:spec.units.indices.contains(from) ? spec.units[from] : "",value:$amount) }; Section("결과") { if let x = Calc.number(amount), spec.factors.indices.contains(from), spec.factors.indices.contains(to) { let result = x*spec.factors[from]/spec.factors[to]; if result.isFinite { Metric(title:spec.id+" 변환",value:result.formatted(.number.precision(.significantDigits(1...8)))+" "+spec.units[to]) } else { Text("범위를 초과했습니다.") } } else { Text("값을 입력하세요.").foregroundStyle(.secondary) } } }.navigationTitle("공학 계산").scrollDismissesKeyboard(.interactively) }
}
struct TaskItem: Codable, Identifiable { var id = UUID(); var title:String; var done = false }
struct NotesView: View {
    @AppStorage("notes.v1") private var note = ""; @AppStorage("tasks.v1") private var data = Data(); @State private var task = ""
    var tasks: [TaskItem] { (try? JSONDecoder().decode([TaskItem].self,from:data)) ?? [] }
    func save(_ list:[TaskItem]) { if let encoded = try? JSONEncoder().encode(list) { data = encoded } }
    var body: some View { Form { Section("개인 메모 · 자동 저장") { TextEditor(text:$note).frame(minHeight:140) }; Section("할 일") { HStack { TextField("새 할 일",text:$task); Button { let text = task.trimmingCharacters(in:.whitespacesAndNewlines); if !text.isEmpty { save(tasks+[TaskItem(title:text)]); task = "" } } label: { Image(systemName:"plus.circle.fill").font(.title2) }.buttonStyle(.borderless).disabled(task.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty) }; ForEach(tasks) { item in Button { var list = tasks; if let i = list.firstIndex(where:{$0.id == item.id}) { list[i].done.toggle(); save(list) } } label: { HStack { Image(systemName:item.done ? "checkmark.circle.fill":"circle"); Text(item.title).strikethrough(item.done).foregroundStyle(.primary); Spacer() } }.buttonStyle(.plain) }.onDelete { indexes in var list = tasks; list.remove(atOffsets:indexes); save(list) } }; Section { Text("서버로 전송하지 않습니다. 앱 삭제 시 기록이 사라질 수 있습니다. 회사 기밀이나 민감정보를 입력하지 마세요.").font(.caption).foregroundStyle(.secondary) } }.navigationTitle("WORK & STUDY").scrollDismissesKeyboard(.interactively) }
}
