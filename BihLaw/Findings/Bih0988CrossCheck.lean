import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0988, cross-check (MH-1205)

Second formalization, written without reading `BihLaw.Findings.Bih0988` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1205 and the texts in
`corpus/canton-zenicko-dobojski/zakon-o-obrazovanju-odraslih/`, `corpus/canton-zenicko-dobojski/zakon-o-osnovnoj-skoli/` and
`corpus/state/okvirni-zakon-o-osnovnom-i-srednjem-obrazovanju-u-bosni-i-hercegovini/`.

**The texts.**

* Cantonal adult education law čl. 46: "Troškovi obrazovanja odraslih koji nisu pokriveni iz javnih sredstava mogu biti finansirani
  iz sredstava polaznika programa obrazovanja, poslodavaca, …"
* čl. 44 st. 1 tač. a: "U budžetu Kantona obavezno se osiguravaju sredstva za: a) troškove izvođenja programa osnovnog obrazovanja
  odraslih za osobe koje imaju neprekidno mjesto prebivališta na području Zeničko-dobojskog kantona najmanje 12 mjeseci prije
  raspisivanja javnog poziva"
* čl. 2 tač. a: "odrasli su lica starija od 15 godina koja nisu završila osnovno obrazovanje, …"; čl. 23 st. 2 says the same of the
  participant ('polaznik').
* čl. 24 st. 4 tač. f: the notice of enrolment states "visinu školarine po jednom polazniku, ukoliko obrazovanje nije finansirano
  ili sufinansirano iz budžeta, javnih prihoda i dr."
* State framework law čl. 16 st. 5: "Obavezno obrazovanje je besplatno. Besplatno osnovno obrazovanje osigurava se svoj djeci."
  St. 6: "Dijete u smislu ovog zakona je svaka osoba do navršene osamnaeste godine života."

**Reading.** The second sentence of st. 5 is not limited to the compulsory years or to the regular school: it secures free primary
education to every child, and st. 6 makes a child of everyone under 18. The primary education of adults is primary education: it is
formal education (cantonal čl. 7 st. 3 tač. a) up to the ninth-grade certificate (čl. 26 st. 2). The framework law reaches it: čl. 1
regulates the principles of adult education too, binds the cantonal authorities and the institutions registered for adult education,
and says "Principi i standardi utvrđeni ovim zakonom … ne mogu se smanjivati"; čl. 20 st. 3 has the cantons regulate adult education
"u skladu s principima i standardima definiranim ovim zakonom"; čl. 59 st. 3 has cantonal laws brought into line with it.
Free means that the child pays nothing for the programme.

**A narrower reading, and why it is not taken.** 'Besplatno' could be limited to the compulsory education of the first sentence
(st. 2: from the age of six, at least eight years). The second sentence would then add nothing, and st. 6 would reach to 18 without need.

**Clauses that might reconcile the two, and do not.**

* Čl. 46 presupposes costs not covered from public funds, from whatever budget (čl. 44, čl. 45 tač. c). That is a condition of the
  permission (`Situation.covered`), not a rule that a child's costs are covered: čl. 44 has the canton cover them only after 12 months.
* Zakon o osnovnoj školi čl. 5 st. 1, 2 repeats the state rule within the canton, but its čl. 19 st. 13 refers the primary education
  of adults to "Zakon o obrazovanju odraslih". No clause of čl. 46 gives way to either law, so no `yields` is set. (The blind
  version stopped here; see the next section.)

**Added after the comparison with the first module.** Zakon o osnovnoj školi (3/18) is a later law of the same canton, and its
čl. 5 st. 1 ("Osnovno obrazovanje je obavezno i besplatno za svu djecu") has the words, and st. 2 the definition of a child, on which
the state rule rests here. Read as the state rule is read above, it reaches a child in the adult programme, which primary schools
also run (čl. 4 st. 3, čl. 25 st. 1) and čl. 110 tač. c counts among the canton's needs in primary education. Then it prevails over
čl. 46 as the later law (`settled_by_primarySchoolLaw`), the cantonal order itself makes the child's place free, and nothing is
left to collide with the state law. Against that stands čl. 19 st. 13. The text leaves open which reading is right, so `conflict` holds
only on the reading that čl. 5 does not reach the adult programme.

The programme's cost (`Situation.cost`) was also added then: čl. 46 allows the financing of costs, not a charge above them.

**The witness.** A person of 16 without finished primary school moved to the canton 6 months before the public call and enrols in the
primary programme for adults; no other public budget meets the cost. Čl. 46 lets the cost come from the participant; čl. 16 st. 5
has the education provided free.
-/

namespace BihLaw.Findings.Bih0988CrossCheck

open BihLaw

/-- A person enrolled in a programme of adult education in Zeničko-dobojski kanton. -/
structure Situation where
  /-- completed years of age -/
  age : Nat
  /-- 'završila osnovno obrazovanje' -/
  finishedPrimary : Bool
  /-- has the status of a pupil or student (čl. 2 tač. a, čl. 23 st. 2) -/
  pupilOrStudent : Bool
  /-- the programme is one of primary education ('program osnovnog obrazovanja odraslih', čl. 7 st. 3 tač. a) -/
  primaryProgramme : Bool
  /-- the provider is an institution registered for education (state čl. 1; cantonal čl. 13) -/
  registeredProvider : Bool
  /-- months of uninterrupted residence in the canton before the public call (čl. 44 st. 1 tač. a) -/
  residenceMonths : Nat
  /-- the cost is met from other public funds, with no duty of the canton under čl. 44 st. 1 (čl. 44 st. 2, 3, čl. 45) -/
  otherPublicFunds : Bool
  /-- the cost of the person's place in the programme, in fening -/
  cost : Nat

/-- Čl. 44 st. 1 tač. a: the cantonal budget must cover the primary programme of this person. -/
def Situation.cantonMustFund (s : Situation) : Prop := s.primaryProgramme = true ∧ 12 ≤ s.residenceMonths

/-- The cost is 'pokriven iz javnih sredstava'. -/
def Situation.covered (s : Situation) : Prop := s.cantonMustFund ∨ s.otherPublicFunds = true

/-- Čl. 2 tač. a, čl. 23 st. 2: over 15 without finished primary education, or over 18. The status of a pupil or student is
excluded for both, the stricter reading of the sentence. A person is over 15 (18) once 15 (18) years are completed. -/
def Situation.adultParticipant (s : Situation) : Prop :=
  ((15 ≤ s.age ∧ s.finishedPrimary = false) ∨ 18 ≤ s.age) ∧ s.pupilOrStudent = false

/-- How the cost of the programme is met: what the participant pays, in fening. -/
structure Conduct where
  paidByParticipant : Nat

/-- Čl. 46 with čl. 2 tač. a and čl. 44 st. 1 tač. a: the cost of a participant's education that public funds do not cover may be
financed from the participant's means, up to the whole cost. -/
def participantMayPay : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o obrazovanju odraslih"
      gazette := "Službene novine Zeničko-dobojskog kantona 5/14, 13/18", article := "čl. 46" }
  enacted := 20141108
  scope s := s.adultParticipant ∧ ¬ s.covered
  deontic := .permission fun s c => c.paidByParticipant ≤ s.cost

/-- State čl. 16 st. 5, 6 with čl. 1: primary education by a registered institution, of a person under 18, is free. -/
def freeForChildren : Norm Situation Conduct where
  source :=
    { jurisdiction := .state, rank := .law
      act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
      gazette := "Službeni glasnik BiH 18/03", article := "čl. 16 st. 5, 6" }
  enacted := 20030701
  scope s := s.age < 18 ∧ s.primaryProgramme = true ∧ s.registeredProvider = true
  deontic := .duty fun _ c => c.paidByParticipant = 0

/-- They collide for everyone both govern whose place costs anything. -/
theorem collide_of_scopes {s : Situation} (hp : participantMayPay.scope s) (hf : freeForChildren.scope s)
    (hc : 0 < s.cost) : Collide participantMayPay freeForChildren s :=
  ⟨Norm.applies_of_no_exceptions rfl hp, Norm.applies_of_no_exceptions rfl hf, ⟨s.cost⟩, Nat.le_refl _,
    fun h => Nat.lt_irrefl 0 (h ▸ hc : 0 < 0)⟩

/-- Control: a person resident for 12 months is covered by the canton, and the permission does not reach them. -/
theorem no_collision_of_resident {s : Situation} (hp : s.primaryProgramme = true) (h : 12 ≤ s.residenceMonths) :
    ¬ Collide participantMayPay freeForChildren s :=
  fun hc => hc.1.1.2 (Or.inl ⟨hp, h⟩)

/-- Control: at 18 the state rule no longer applies. -/
theorem no_collision_of_grown {s : Situation} (h : 18 ≤ s.age) : ¬ Collide participantMayPay freeForChildren s :=
  fun hc => Nat.not_lt.mpr h hc.2.1.1.1

def newcomer : Situation :=
  { age := 16, finishedPrimary := false, pupilOrStudent := false, primaryProgramme := true, registeredProvider := true
    residenceMonths := 6, otherPublicFunds := false, cost := 50000 }

/-- The 16-year-old (the cost of 500 KM is assumed; any does) who moved to the canton 6 months before the call: over 15 without finished primary school, so an 'adult' of the
cantonal law whose cost the canton need not cover (čl. 46), and a child of the state law, whose primary education is free. Two legal
orders, and neither law yields. -/
theorem conflict : GenuineConflict participantMayPay freeForChildren :=
  ⟨newcomer,
    collide_of_scopes ⟨⟨Or.inl ⟨by decide, rfl⟩, rfl⟩, by simp [Situation.covered, Situation.cantonMustFund, newcomer]⟩
      ⟨by decide, rfl, rfl⟩ (by decide),
    unsettled_of_order_ne (by simp [participantMayPay, freeForChildren]) (fun h => h) (fun h => h)⟩

/-- Cantonal Zakon o osnovnoj školi čl. 5 st. 1, 2, on the reading that it reaches a child in the adult programme: "Osnovno
obrazovanje je obavezno i besplatno za svu djecu"; "Dijete, u smislu ovog zakona, je svaka osoba do navršene osamnaeste godine
života." In force on the eighth day after 2 March 2018 (čl. 121). -/
def primarySchoolLawFree : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o osnovnoj školi"
      gazette := "Službene novine Zeničko-dobojskog kantona 3/18", article := "čl. 5 st. 1, 2" }
  enacted := 20180310
  scope s := s.age < 18 ∧ s.primaryProgramme = true
  deontic := .duty fun _ c => c.paidByParticipant = 0

def grown : Situation := { newcomer with age := 40 }

/-- On that reading the later cantonal law is settled over čl. 46 (which 13/18, the later amendment of the adult education law,
did not touch): čl. 46 is not the special rule, as it governs participants of any age. -/
theorem settled_by_primarySchoolLaw : Settled primarySchoolLawFree participantMayPay := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [primarySchoolLawFree, participantMayPay], by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have hs : participantMayPay.scope grown :=
      ⟨⟨Or.inl ⟨by decide, rfl⟩, rfl⟩, by simp [Situation.covered, Situation.cantonMustFund, grown, newcomer]⟩
    exact absurd (hp.2.2.1 grown hs).1 (by decide)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by simp [participantMayPay])
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih0988CrossCheck
