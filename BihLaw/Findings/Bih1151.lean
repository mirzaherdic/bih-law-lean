import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1151: A child over 15 without finished primary school in primary education for adults in Hercegovačko-neretvanski kanton: costs not covered from public funds may be charged to the participant (Zakon o obrazovanju odraslih čl. 52 st. 2, čl. 53 st. 1 tač. a, čl. 34 st. 3 tač. f) vs free primary education for every child under 18 (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 5–6)

Formalized in MH-931; twin of BIH-0988 (Zeničko-dobojski kanton).

Framework law čl. 16 st. 5: 'Obavezno obrazovanje je besplatno. Besplatno osnovno obrazovanje osigurava se svoj djeci.'
st. 6: 'Dijete u smislu ovog zakona je svaka osoba do navršene osamnaeste godine života.' čl. 20 st. 3: adult education is regulated by the
entities and cantons 'u skladu s principima i standardima definiranim ovim zakonom'.

Adult education law ("ADU", 4/18). čl. 4 tač. e: 'Odrasli su osobe starije od 15 godina koje nisu završile osnovno obrazovanje, …'.
čl. 52 st. 2: 'Finansiranje obrazovanja odraslih vrši se iz javnih sredstava, sredstava polaznika, …'. čl. 53 st. 1 tač. a: the canton's budget
must hold funds for 'troškove izvođenje programa osnovnog obrazovanja odraslih koji vrše javne ustanove za osobe koje imaju neprekidno mjesto
prebivališta na području Kantona najmanje godinu dana prije raspisivanja javnog poziva'. čl. 34 st. 3 tač. f: the competition states 'visinu
školarine po polazniku, ukoliko obrazovanje nije finansirano ili sufinansirano iz budžeta ili na drugi način'; čl. 35 st. 2 tač. c: so does the
contract. čl. 57 st. 1 tač. h fines charging only for costs financed from public funds.

**The reading the result rests on** (`Reading`). The canton's own Zakon o osnovnom odgoju i obrazovanju (5/00 … 7/22) says in čl. 5 st. 2 that
primary education is compulsory for all children from 6 to 18, and in st. 3: 'Obvezno osnovno obrazovanje i odgoj je besplatano za svu djecu …'.
* `leftToAdultLaw`: čl. 5 does not reach the adult programme. Čl. 1 st. 3 names 'obvezno osnovnog obrazovanje i odgoj' and 'obrazovanje odraslih
  osoba' as different things, čl. 2 leaves primary education of adults to a special regulation, and the later ADU čl. 60 ended that law's
  chapter on it. ADU čl. 3 st. 3 calls in the school laws only on questions it does not regulate itself, and it regulates financing.
  `conflict` is proved on this reading.
* `freeForEveryChild`: a person under 18 remains a child in compulsory education also in the adult programme, and the canton's own law makes it
  free; then nothing collides (`no_collision_primaryLaw`).
The text points to the first reading more clearly than in BIH-0988, but does not say so in words.

Other choices.
* Situation: a person in a programme of primary education for adults (or not). Conduct: what the person pays for it, in fening.
* The framework's second sentence of st. 5 speaks of all children and of primary education as such, not only of regular school.
* The ADU rule is a permission: participants' money is a lawful source, a tuition fee is stated where no other source pays. It opens only for
  costs public funds do not cover. Čl. 53 obliges the canton to cover residents of a year in public institutions; for others cover is possible
  (čl. 54 st. 2, čl. 52 st. 2) but not owed: `otherFunds`. With it there is no collision (`no_collision_covered`).
* That a regular primary school might take the child free of charge does not make the adult programme free.
* 'starije od 15 godina' is counted in completed months, from the first month after the 15th birthday.
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question
  this module does not decide; no clause orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1151

/-- How the canton's primary education law čl. 5 bears on a child in the adult programme. -/
inductive Reading where
  | leftToAdultLaw
  | freeForEveryChild
  deriving DecidableEq, Repr

/-- A person in education in Hercegovačko-neretvanski kanton. -/
structure Participant where
  /-- In a programme of primary education for adults (ADU čl. 23 st. 1 tač. a). -/
  adultPrimary : Bool
  /-- Completed months of life. -/
  ageMonths : Nat
  finishedPrimary : Bool
  /-- A public institution runs the programme (ADU čl. 53 st. 1 tač. a). -/
  publicInstitution : Bool
  /-- Months of uninterrupted 'prebivalište' in the canton before the public call. -/
  residenceMonths : Nat
  /-- Funds other than those čl. 53 st. 1 tač. a obliges the canton to hold cover the costs. -/
  otherFunds : Bool
  /-- The costs of the person's place in the programme, in fening. -/
  cost : Nat
  deriving Repr

def frameworkSource : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article := "čl. 16 st. 5" }

def aduSource : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o obrazovanju odraslih Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/18", article := "čl. 52 st. 2" }

def primaryLawSource : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o osnovnom odgoju i obrazovanju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00, 4/04, 5/04, 1/14, 7/16, 7/22", article := "čl. 5 st. 3" }

/-- ADU čl. 53 st. 1 tač. a: the canton must hold the funds for this place. -/
def Participant.cantonMustFund (p : Participant) : Prop := p.publicInstitution = true ∧ 12 ≤ p.residenceMonths

/-- Framework čl. 16 st. 5–6 (quoted above). Conditions: primary education; under 18. Compliant: nothing is paid. -/
def frameworkFree : Norm Participant Nat :=
  { source := frameworkSource
    scope := fun p => p.adultPrimary = true ∧ p.ageMonths < 216
    deontic := .duty fun _ paid => paid = 0 }

/-- Primary education law čl. 5 st. 2–3, on the reading that it reaches the adult programme. -/
def primaryLawFree (r : Reading) : Exception Participant :=
  { source := primaryLawSource
    holds := fun p => r = .freeForEveryChild ∧ p.ageMonths < 216 }

/-- ADU čl. 52 st. 2 with čl. 34 st. 3 tač. f, čl. 53 st. 1 tač. a and čl. 4 tač. e (quoted above). Conditions: over 15, primary school not
finished, in the primary programme; the canton need not fund the place and no other funds do. Allowed: that the participant pays up to the
costs. -/
def participantPays (r : Reading) : Norm Participant Nat :=
  { source := aduSource
    scope := fun p => p.adultPrimary = true ∧ 180 < p.ageMonths ∧ p.finishedPrimary = false ∧ ¬ p.cantonMustFund ∧
      p.otherFunds = false
    exceptions := [primaryLawFree r]
    deontic := .permission fun p paid => paid ≤ p.cost }

/-- Every such participant under 18 whose place costs anything. -/
theorem collide_of (p : Participant) (hs : (participantPays .leftToAdultLaw).scope p) (ha : p.ageMonths < 216)
    (hc : 0 < p.cost) : Collide frameworkFree (participantPays .leftToAdultLaw) p := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hs.1, ha⟩, ⟨hs, ?_⟩, p.cost, Nat.le_refl _, ?_⟩
  · intro e he
    simp only [participantPays, List.mem_singleton] at he
    subst he
    exact fun h => Reading.noConfusion h.1
  · intro h
    have h' : p.cost = 0 := h
    omega

/-- Witness: a person of 16 who left school in the eighth grade moves from Zenica to Mostar in June and enrols in September in primary education
for adults at a public school. No other funds cover the place, which costs 500 KM (an assumed figure; any does). -/
def witness : Participant :=
  { adultPrimary := true, ageMonths := 195, finishedPrimary := false, publicInstitution := true, residenceMonths := 3,
    otherFunds := false, cost := 50000 }

/-- The cantonal law lets the child be charged; the framework law makes the child's primary education free. Different legal orders and no
deferring clause: genuine, on the reading that the adult programme is left to the adult education law. -/
theorem conflict : GenuineConflict frameworkFree (participantPays .leftToAdultLaw) :=
  ⟨witness, collide_of witness ⟨rfl, by decide, rfl, fun h => absurd h.2 (by decide), rfl⟩ (by decide) (by decide),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The other reading: the canton's own primary education law makes the programme free for children, and nothing collides. -/
theorem no_collision_primaryLaw (p : Participant) : ¬ Collide frameworkFree (participantPays .freeForEveryChild) p := fun h =>
  not_collide_of_defeated_right ⟨primaryLawFree .freeForEveryChild, List.mem_singleton.mpr rfl, rfl, h.1.1.2⟩ h

/-- Control: a resident of a year in a public institution, whom the canton must fund. -/
theorem no_collision_resident (r : Reading) (p : Participant) (h : p.cantonMustFund) :
    ¬ Collide frameworkFree (participantPays r) p :=
  fun ⟨_, hb, _⟩ => hb.1.2.2.2.1 h

/-- Control: other funds cover the costs. -/
theorem no_collision_covered (r : Reading) (p : Participant) (h : p.otherFunds = true) :
    ¬ Collide frameworkFree (participantPays r) p :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2.2.2.2)

/-- Control: from 18 on the framework law promises nothing. -/
theorem no_collision_of_age (r : Reading) (p : Participant) (h : 216 ≤ p.ageMonths) :
    ¬ Collide frameworkFree (participantPays r) p :=
  fun ⟨ha, _, _⟩ => absurd ha.1.2 (Nat.not_lt_of_le h)

end BihLaw.Findings.Bih1151
