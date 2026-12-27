import BihLaw.Defeasible

/-!
# BIH-3604, second formalization (MH-2522)

Written from the claim and the articles alone. The law on the courts of Brčko District čl. 67 makes the District liable for damage a
court's president, judges and staff cause by unlawful or irregular work in office (st. 1) and lets it claim back what it paid when the
damage was caused intentionally or by gross negligence (st. 2). The Statute čl. 74 says that judges cannot be liable "krivično ni
građanskopravno" for acts done and opinions expressed in the exercise of their duties.

Three readings carry the result, each with a control:

* **The claim for repayment is civil liability.** The judge pays compensation, on the ground of fault, to the District. Čl. 74 does not
  say towards whom the judge is not liable. If it spoke of the injured person only, nothing would collide:
  `no_conflict_if_only_towards_injured`.
* **Gross negligence and intent are inside čl. 74.** It has no exception for them.
* **Immunity left to the state law.** Čl. 38 st. 1 of the law on courts says that the state law on the High Judicial and Prosecutorial
  Council lays down the immunity of judges. Its čl. 87 st. 1 frees them from civil liability for opinions and decisions only. So the
  claim for repayment is read not to reach opinions and decisions (an exception), and the witness is an act that is neither. The
  reference cannot take the case out of the Statute: a law does not limit the Statute. If the state law's narrower immunity did
  replace čl. 74, the conflict would be gone: `no_conflict_if_state_immunity_replaces`.
-/

namespace BihLaw.Findings.Bih3604CrossCheck

/-- Who caused the damage. A court's president is a judge of that court too (Statut čl. 73 st. 3). -/
inductive Person where
  | courtPresident
  | judge
  | courtOfficial
  | courtEmployee
  | legalAidLawyer
  | districtAttorney
  | prosecutor
  deriving Repr, DecidableEq

/-- The degree of fault. -/
inductive Fault where
  | none
  | ordinaryNegligence
  | grossNegligence
  | intent
  deriving Repr, DecidableEq

/-- Damage was caused to a natural or legal person. -/
structure Situation where
  person : Person
  /-- The act was done in the performance of official duties. -/
  inOffice : Bool
  /-- The work was unlawful or irregular (čl. 67 st. 1). -/
  unlawfulOrIrregular : Bool
  /-- The act is an opinion given or a decision taken in office (VSTV law čl. 87 st. 1). -/
  opinionOrDecision : Bool
  fault : Fault
  /-- The District has paid the injured person ("plaćenog iznosa"). -/
  districtPaid : Bool
  /-- Whole months gone since it paid. -/
  monthsSincePayment : Nat
  deriving Repr, DecidableEq

/-- Whom the person who caused the damage is made to compensate. -/
inductive Conduct where
  | nobody
  | theDistrict
  | theInjured
  deriving Repr, DecidableEq

def courtsLaw (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o sudovima Brčko distrikta BiH"
    gazette := "Službeni glasnik Brčko distrikta BiH 18/20 (prečišćeni tekst: 19/07, 39/09, 31/11)"
    article }

def statuteSource : Source :=
  { jurisdiction := .brcko, rank := .constitution, act := "Statut Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09 (prečišćeni tekst Stručne službe Skupštine, 14. 1. 2010.), 40/26 (Amandman I)"
    article := "čl. 74" }

/-- Čl. 67 st. 3: "Regresni zahtjev za naknadu štete iz stava 2 ovog člana zastarijeva u toku od šest mjeseci računajući od dana
isplaćene naknade." -/
def timeBarred : Exception Situation :=
  { source := courtsLaw "čl. 67 st. 3"
    holds := fun s => 6 ≤ s.monthsSincePayment }

/-- Those who judge. -/
def Person.isJudge : Person → Prop
  | .courtPresident | .judge => True
  | _ => False

/-- Čl. 38 st. 1: "Odredbama Zakona o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine propisani su … imunitet u vršenju
funkcije …". That law, čl. 87 st. 1: a judge may not "odgovarati u građanskom postupku za mišljenja koja daje ili za odluke koje donese u
okviru svojih službenih dužnosti". -/
def stateImmunity : Exception Situation :=
  { source := courtsLaw "čl. 38 st. 1"
    holds := fun s => s.person.isJudge ∧ s.opinionOrDecision = true }

/-- Čl. 67 st. 2: "Brčko distrikt BiH može zahtijevati da predsjednik, sudije, službenici i namještenici izvrše naknadu plaćenog iznosa za
štetu samo ukoliko je šteta prouzrokovana namjerno ili iz krajnje nepažnje." The damage is that of st. 1: "koju u vršenju službe svojim
nezakonitim ili nepravilnim radom predsjednik, sudije, službenici i namještenici suda nanesu fizičkoj ili pravnoj osobi tokom obavljanja
svojih službenih dužnosti". -/
def recourse : Norm Situation Conduct :=
  { source := courtsLaw "čl. 67 st. 2"
    enacted := 20070717
    scope := fun s =>
      (s.person = .courtPresident ∨ s.person = .judge ∨ s.person = .courtOfficial ∨ s.person = .courtEmployee) ∧
      s.inOffice = true ∧ s.unlawfulOrIrregular = true ∧ s.districtPaid = true ∧
      (s.fault = .grossNegligence ∨ s.fault = .intent)
    exceptions := [timeBarred, stateImmunity]
    deontic := .permission fun _ c => c = .theDistrict }

/-- Čl. 74: "Sudije, advokati Kancelarije za pravnu pomoć, pravobranioci i tužioci ne mogu biti krivično ni građanskopravno odgovorni za
djela počinjena i mišljenja izražena u vršenju svojih dužnosti." No degree of fault, no payment and no person to whom the liability
would run is named. -/
def immunity : Norm Situation Conduct :=
  { source := statuteSource
    scope := fun s =>
      (s.person.isJudge ∨ s.person = .legalAidLawyer ∨ s.person = .districtAttorney ∨ s.person = .prosecutor) ∧ s.inOffice = true
    deontic := .duty fun _ c => c = .nobody }

/-- A judge of the Basic Court, while taking evidence in a case, destroys through gross negligence a party's original object handed in
as evidence. This is irregular work in office and neither an opinion nor a decision. The District paid the party a month ago. -/
def witness : Situation :=
  { person := .judge, inOffice := true, unlawfulOrIrregular := true, opinionOrDecision := false
    fault := .grossNegligence, districtPaid := true, monthsSincePayment := 1 }

theorem recourse_applies : recourse.applies witness := by
  refine ⟨⟨Or.inr (Or.inl rfl), rfl, rfl, rfl, Or.inl rfl⟩, ?_⟩
  intro e he
  simp only [recourse, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · show ¬ 6 ≤ 1
    decide
  · intro h; cases h.2

theorem immunity_applies : immunity.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inl trivial, rfl⟩

theorem unsettled : ¬ Settled recourse immunity ∧ ¬ Settled immunity recourse :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **BIH-3604.** In the witness situation the District may claim from the judge what it paid, and the Statute says the judge has no
civil liability for the act. A law against the Statute: the Statute is applied, and the law is contrary to it where they collide. -/
theorem conflict : GenuineConflict recourse immunity :=
  ⟨witness, ⟨recourse_applies, immunity_applies, .theDistrict, rfl, fun h => by cases h⟩, unsettled⟩

/-- The Statute's norm is the one to apply. -/
theorem statute_prevails : Prevails immunity recourse witness :=
  (superior_beats_posterior (a := immunity) (b := recourse) rfl (by decide) (fun h => h) (fun h => h) immunity_applies recourse_applies).2

/-- Control: čl. 74 read as immunity from the injured person's claim only. -/
def immunityTowardsInjured : Norm Situation Conduct :=
  { immunity with deontic := .duty fun _ c => c ≠ .theInjured }

theorem no_conflict_if_only_towards_injured : ¬ GenuineConflict recourse immunityTowardsInjured := by
  rintro ⟨s, ⟨_, _, c, hc, hn⟩, _⟩
  have hc' : c = .theDistrict := hc
  exact hn (by rw [hc']; intro h; cases h)

/-- Control: for judges, čl. 74 replaced by the state law's immunity for opinions and decisions only. -/
def immunityAsStateLaw : Norm Situation Conduct :=
  { immunity with scope := fun s => s.person.isJudge ∧ s.inOffice = true ∧ s.opinionOrDecision = true }

theorem no_conflict_if_state_immunity_replaces : ¬ GenuineConflict recourse immunityAsStateLaw := by
  rintro ⟨s, ⟨hr, hi, _⟩, _⟩
  exact hr.2 stateImmunity (by simp [recourse]) ⟨hi.1.1, hi.1.2.2⟩

/-- Control: a claim against an official or employee of the court meets no immunity. -/
theorem no_conflict_for_staff (s : Situation) (h : s.person = .courtOfficial ∨ s.person = .courtEmployee) :
    ¬ GenuineConflictAt recourse immunity s := by
  intro hg
  have h' := hg.1.2.1.1.1
  rcases h with h | h <;> simp [h, Person.isJudge] at h'

end BihLaw.Findings.Bih3604CrossCheck
