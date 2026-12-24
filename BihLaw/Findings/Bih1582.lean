import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-1582: carrying an unused 2026 appropriation of Zapadnohercegovački kanton into 2027 for a capital project of special importance

Formalized in MH-1110.

Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu (Narodne novine ŽZH 28/25, 14/26; "ZIP"):
* čl. 58 st. 2: 'Aproprijacije se mogu prenositi u narednu fiskalnu godinu za financiranje kapitalnih projekata iz posebnih fondova, kao i za
  financiranje kapitalnih projekata od posebnog značaja za razvoj gospodarstva ili poboljšanja uspješnosti.'
* čl. 58 st. 1: unused appropriations on the listed economic codes 'ističu 31. siječnja naredne fiskalne godine'; st. 2 is the exception to it.
* čl. 63 st. 1: 'U slučaju da drugi zakoni i propisi sadrže odredbe o načinu izvršavanja Proračuna i pravima i obvezama korisnika proračunskih
  sredstava, koje su u suprotnosti s ovim Zakonom, primjenjivat će se odredbe ovog Zakona.'

Zakon o proračunima u Županiji Zapadnohercegovačkoj (30/20, 41/23, 12/25, 8/26; "ZP"):
* čl. 56 st. 1: 'Odobrene aproprijacije za fiskalnu godinu mogu se koristiti do 31. siječnja naredne godine.'
* čl. 56 st. 2: carry-over 'za financiranje kapitalnih projekata iz posebnih fondova'.
* čl. 56 st. 3, 4: carry-over 'za financiranje višegodišnjih kapitalnih ulaganja iz usvojenih programa javnih investicija, a koji su iskazani u
  tabeli pregleda višegodišnjih kapitalnih ulaganja', if the investment goes on, at the user's request, by decision of the Government.
* čl. 2 lll: such an investment has 'najmanje 500.000 KM' and lasts 'najmanje tri godine'.
* čl. 46: unused earmarked revenue and receipts go over into the next year's budget.
* čl. 102: 'U slučaju da su odredbe drugih zakona i propisa u suprotnosti s ovim Zakonom, primjenjivat će se ovaj Zakon.'

Zakon o budžetima u Federaciji BiH (102/13 … 6/26) čl. 58 st. 1 to 4 and 48: the same limit and the same exceptions; čl. 66: 'Odredbe čl. od 46.
do 65. ovog zakona shodno se primjenjuju kod izvršavanja budžeta kantona, gradova i općina i vanbudžetskih fondova.'

**The limit is a limit.** Čl. 56 st. 1 has no 'samo', but an appropriation is a legal authority with an end (čl. 2 a), st. 1 sets that end, and st.
2 and 3 would have no function if it could be used later without them.

**Priority (the same in BIH-1582, 1584 and 1587).** Each law says that it applies where another law is contrary to it. Both clauses are encoded as
`overrides`, both reach this pair (the carry-over is a matter of executing the budget: chapter VIII of ZP is 'Izvršavanje proračuna'), and they
point opposite ways. So nothing is settled, although ZIP is also the later and the narrower law. If čl. 102 is read as not reaching a later
budget execution law, ZIP prevails and there is no defect between the two cantonal laws (`settled_if_102_stops`); the pair with the FBiH law
remains (`conflict_fbih`).

Modelling choices. Situation: one approved, unused appropriation of the canton. Conduct: the day on which it is used.
-/

namespace BihLaw.Findings.Bih1582

open BihLaw

/-- An approved appropriation of the cantonal budget, not used by the end of its fiscal year. -/
structure Appropriation where
  /-- the fiscal year for which it was approved -/
  year : Nat
  capitalProject : Bool
  /-- the project is financed from a special fund -/
  specialFund : Bool
  /-- financed from earmarked revenue or receipts (ZP čl. 45, 46) -/
  earmarked : Bool
  /-- value of the investment, KM -/
  value : Nat
  /-- its duration, years -/
  duration : Nat
  /-- in an adopted programme of public investments and in the table of multi-year capital investments -/
  inProgrammeAndTable : Bool
  /-- the investment goes on (ZP čl. 56 st. 3) -/
  continues : Bool
  /-- the user asked for the carry-over and the Government decided on it (ZP čl. 56 st. 3, 4) -/
  approvedCarryOver : Bool

def order : Jurisdiction := .canton "Zapadnohercegovački"
def zipAct : String := "Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu"
def zpAct : String := "Zakon o proračunima u Županiji Zapadnohercegovačkoj"

def zipSource (article : String) : Source :=
  { jurisdiction := order, rank := .law, act := zipAct, gazette := "Narodne novine Županije Zapadnohercegovačke 28/25, 14/26", article }
def zpSource (article : String) : Source :=
  { jurisdiction := order, rank := .law, act := zpAct,
    gazette := "Narodne novine Županije Zapadnohercegovačke 30/20, 41/23, 12/25, 8/26", article }
def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o budžetima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26",
    article }

/-- ZIP čl. 58 st. 2: the law gives no criteria. -/
def significant : OpenTerm Appropriation :=
  { term := "kapitalnih projekata od posebnog značaja za razvoj gospodarstva ili poboljšanja uspješnosti"
    source := zipSource "čl. 58 st. 2"
    decidedBy := "the Government and the Ministry of Finance when they execute the budget"
    why := "the law does not say what makes a capital project specially important" }

/-- ZIP čl. 58 st. 2 with čl. 63 st. 1 and 65 (quoted above).

Conditions: an appropriation of the fiscal year 2026; for a capital project; from a special fund, or of special importance (open term). Allows:
use on any day of the next fiscal year. -/
def zip : Norm Appropriation Date :=
  { source := zipSource "čl. 58 st. 2"
    enacted := 20251223
    scope := fun a => a.year = 2026 ∧ a.capitalProject = true ∧ (a.specialFund = true ∨ significant.Holds a)
    overrides := fun src => src.act ≠ zipAct
    deontic := .permission fun a day => day.Valid ∧ day.year = a.year + 1 }

/-- Used not later than 31 January of the next year. -/
def InTime (a : Appropriation) (day : Date) : Prop := day ≤ (⟨a.year + 1, 1, 31⟩ : Date)

/-- The cases in which the budget law itself lets an appropriation go over. -/
def carryOvers (src : String → Source) (fund multi earmarked : String) : List (Exception Appropriation) :=
  [ { source := src fund, holds := fun a => a.capitalProject = true ∧ a.specialFund = true },
    { source := src multi
      holds := fun a => 500000 ≤ a.value ∧ 3 ≤ a.duration ∧ a.inProgrammeAndTable = true ∧ a.continues = true ∧ a.approvedCarryOver = true },
    { source := src earmarked, holds := fun a => a.earmarked = true } ]

/-- ZP čl. 56 st. 1 with its exceptions (quoted above) and čl. 102.

Conditions: an approved appropriation for a fiscal year (the situation type). Compliant: used by 31 January of the next year. -/
def zp : Norm Appropriation Date :=
  { source := zpSource "čl. 56 st. 1"
    enacted := 20201231
    scope := fun _ => True
    exceptions := carryOvers zpSource "čl. 56 st. 2" "čl. 56 st. 3, 4, čl. 2 st. 1 tač. lll" "čl. 46"
    overrides := fun src => src.act ≠ zpAct
    deontic := .duty InTime }

/-- The FBiH budget law čl. 58 st. 1 with its exceptions, applied to the cantons by čl. 66. The minimum value and duration are taken from ZP, so the
exception is not made narrower than the canton's. -/
def fbih : Norm Appropriation Date :=
  { source := fbihSource "čl. 58 st. 1, čl. 66"
    enacted := 20140102
    scope := fun _ => True
    exceptions := carryOvers fbihSource "čl. 58 st. 2" "čl. 58 st. 3, 4" "čl. 48"
    deontic := .duty InTime }

/-- 300.000 KM approved for 2026 for a one-year capital project, paid from general revenue, not from a special fund. -/
def witness : Appropriation :=
  { year := 2026, capitalProject := true, specialFund := false, earmarked := false, value := 300000, duration := 1,
    inProgrammeAndTable := false, continues := true, approvedCarryOver := false }

theorem not_excepted (src : String → Source) (f m e : String) : ∀ x ∈ carryOvers src f m e, ¬ x.holds witness := by
  intro x hx h
  simp only [carryOvers, List.mem_cons, List.not_mem_nil, or_false] at hx
  rcases hx with rfl | rfl | rfl
  · exact Bool.noConfusion h.2
  · exact absurd h.1 (by decide)
  · exact Bool.noConfusion h

/-- Used on 1 June 2027: allowed by ZIP, too late under both budget laws. -/
theorem clash : Deontic.Clash zip.deontic (.duty InTime) witness :=
  ⟨⟨2027, 6, 1⟩, ⟨by decide, rfl⟩, show ¬ ((⟨2027, 6, 1⟩ : Date) ≤ ⟨2027, 1, 31⟩) by decide⟩

theorem zip_applies (h : Determined [significant] witness) : zip.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr (h _ (List.mem_singleton.2 rfl))⟩

theorem acts_ne : zipAct ≠ zpAct := by decide

/-- Each law's clause puts that law first. -/
theorem unsettled : ¬ Settled zip zp ∧ ¬ Settled zp zip :=
  ⟨fun h => h.2 .express (Or.inr ⟨acts_ne, rfl, rfl⟩), fun h => h.2 .express (Or.inr ⟨Ne.symm acts_ne, rfl, rfl⟩)⟩

/-- The canton approved 300.000 KM for 2026 for a one-year capital project of special importance for economic development (as the Government
determines) and did not spend it. ZIP lets the money go over into 2027 and be used in June; under ZP it could be used until 31 January, and none of
its carry-overs covers the project: no special fund, no earmarked revenue, under 500.000 KM and three years. -/
theorem conflict (h : Determined [significant] witness) : GenuineConflict zip zp :=
  ⟨witness, ⟨zip_applies h, ⟨trivial, not_excepted _ _ _ _⟩, clash⟩, unsettled⟩

/-- The same appropriation against the FBiH budget law: another legal order, so no rule reconciles the two. -/
theorem conflict_fbih (h : Determined [significant] witness) : GenuineConflict zip fbih :=
  ⟨witness, ⟨zip_applies h, ⟨trivial, not_excepted _ _ _ _⟩, clash⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- An appropriation for 2027: only ZP governs. -/
def later : Appropriation := { witness with year := 2027 }

/-- Control, the other reading of ZP čl. 102 (it does not reach a later budget execution law): ZIP is settled over ZP. -/
theorem settled_if_102_stops : Settled zip { zp with overrides := fun _ => False } := by
  refine ⟨⟨.express, rfl, Or.inr ⟨Ne.symm acts_ne, rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (hp.2.2.1 later trivial).1 (by decide)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · exact Jurisdiction.noConfusion h
    · exact h

/-- Control: a project financed from a special fund goes over under both laws; there is no collision. -/
theorem no_collision_special_fund (a : Appropriation) (hc : a.capitalProject = true) (hf : a.specialFund = true) : ¬ Collide zip zp a :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, hc, hf⟩

end BihLaw.Findings.Bih1582
