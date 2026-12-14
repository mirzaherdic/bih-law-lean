import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0057: severance of at least one third of a monthly pay per year of work (čl. 194 st. 2) vs not more than six monthly pays (čl. 194 st. 3)

Zakon o radu of Republika Srpska (Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka
Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26; the corpus's hand
consolidation, not an official consolidated text; RS numbers no paragraphs, so 'st. N' is the N-th
paragraph). Formalized in MH-72.

A worker employed for an indefinite term is dismissed by the employer after at least two years of
continuous work, on a ground čl. 194 st. 1 does not exclude. St. 2 sets the severance at no less than
one third of the worker's average net monthly pay of the last three months for each completed year of
work with the employer; st. 3 says the severance 'iz stava 2' may not exceed six average monthly pays
of the last three months. Once the years times the net pay exceed eighteen of the pays st. 3 counts,
no amount meets both (`no_amount_of_long_service`).

Modelling choices.
* Amounts are whole KM; 'najmanje u visini jedne trećine … za svaku navršenu godinu' is
  `years * netPay ≤ 3 * amount`, which avoids fractions.
* St. 3 does not say whether its 'prosječnih mjesečnih plata' is net pay, as in st. 2, or gross pay.
  The situation carries `capPay`, the pay st. 3 counts, whichever it is; the witness takes it larger
  than the net pay (a gross pay), the reading that leaves the most room, and the conflict still holds.
  On the net reading it holds for every worker with more than 18 completed years (`collide_net`).
* St. 4 ('Izuzetno od stava 2. ovog člana', another benefit agreed instead of severance) is an
  `Exception` of both norms: with no severance there is nothing for st. 3 to cap either.
* Both norms have the same `scope` (st. 3 caps exactly 'otpremnina iz stava 2', which is the
  severance of st. 1), so *lex specialis* does not decide; one act, so *lex posterior* does not; no
  clause says which prevails.
-/

namespace BihLaw.Findings.Bih0057

/-- The ground of the employer's dismissal (čl. 179). -/
inductive Ground where
  /-- čl. 179 st. 1 t. 1: no results of work, or lacks the knowledge and abilities. -/
  | results
  /-- čl. 179 st. 1 t. 2: finally convicted of a crime at or in connection with work. -/
  | conviction
  /-- čl. 179 st. 1 t. 3: technological, economic or organisational changes. -/
  | redundancy
  /-- čl. 179 st. 1 t. 4: refused an annex of the contract. -/
  | refusedAnnex
  /-- čl. 179 st. 1 t. 5: did not return after the suspension of the employment or unpaid leave. -/
  | noReturn
  /-- čl. 179 st. 2: a serious breach of a work obligation. -/
  | seriousBreach
  /-- čl. 179 st. 3: breach of work discipline. -/
  | discipline
  deriving Repr, DecidableEq

/-- 'osim ako mu radni odnos prestaje otkazom ugovora o radu u slučajevima iz člana 179. stav 1.
t. 2) i 5), i st. 2. i 3. istog člana' (čl. 194 st. 1). -/
def excluded : Ground → Bool
  | .conviction | .noReturn | .seriousBreach | .discipline => true
  | .results | .redundancy | .refusedAnnex => false

/-- A worker whose employment ends. -/
structure Case where
  /-- 'zaključio ugovor o radu na neodređeno vrijeme' -/
  indefinite : Bool
  /-- 'radni odnos prestaje otkazom ugovora o radu od strane poslodavca' -/
  dismissedByEmployer : Bool
  ground : Ground
  /-- Years of continuous work with the employer ('neprekidnog rada kod poslodavca'). -/
  continuousYears : Nat
  /-- Completed years of work with the employer ('navršenu godinu rada kod poslodavca'). -/
  completedYears : Nat
  /-- 'neto prosječne mjesečne plate radnika isplaćene u posljednja tri mjeseca', in KM. -/
  netPay : Nat
  /-- 'prosječnih mjesečnih plata isplaćenih radniku u posljednja tri mjeseca' (st. 3), in KM: net or
  gross, as st. 3 is read. -/
  capPay : Nat
  /-- St. 4: employer and worker agreed on another benefit instead of severance. -/
  otherBenefitAgreed : Bool
  deriving Repr

def source (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o radu",
    gazette := "Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26",
    article }

/-- čl. 194 st. 1: "Radniku koji je zaključio ugovor o radu na neodređeno vrijeme, a kojem radni odnos
prestaje otkazom ugovora o radu od strane poslodavca, nakon najmanje dvije godine neprekidnog rada kod
poslodavca, poslodavac je dužan da isplati otpremninu, osim ako …" -/
def severanceDue (s : Case) : Prop :=
  s.indefinite = true ∧ s.dismissedByEmployer = true ∧ 2 ≤ s.continuousYears ∧ excluded s.ground = false

/-- čl. 194 st. 4: "Izuzetno od stava 2. ovog člana, poslodavac i radnik se mogu sporazumjeti da se
radniku obezbijedi neki drugi vid naknade umjesto otpremnine." -/
def otherBenefit : Exception Case :=
  { source := source "čl. 194 st. 4", holds := fun s => s.otherBenefitAgreed = true }

/-- čl. 194 st. 2: "Visina otpremnine iz stava 1. ovog člana utvrđuje se opštim aktom i ugovorom o radu
i zavisi od dužine rada radnika kod poslodavca, a iznosi najmanje u visini jedne trećine neto prosječne
mjesečne plate radnika isplaćene u posljednja tri mjeseca prije prestanka ugovora o radu, za svaku
navršenu godinu rada kod poslodavca."

Conditions encoded: the severance of st. 1 (`severanceDue`); exception: st. 4. Compliant: an amount of
at least one third of the net pay per completed year. -/
def floor : Norm Case Nat :=
  { source := source "čl. 194 st. 2"
    scope := severanceDue
    exceptions := [otherBenefit]
    deontic := .duty fun s amount => s.completedYears * s.netPay ≤ 3 * amount }

/-- čl. 194 st. 3: "Otpremnina iz stava 2 ovog člana ne može biti veća od šest prosječnih mjesečnih
plata isplaćenih radniku u posljednja tri mjeseca prije prestanka ugovora o radu."

Conditions encoded: the severance of st. 2, i.e. of st. 1 (`severanceDue`); exception: st. 4 (no
severance). Compliant: an amount of at most six of the pays st. 3 counts. -/
def cap : Norm Case Nat :=
  { source := source "čl. 194 st. 3"
    scope := severanceDue
    exceptions := [otherBenefit]
    deontic := .duty fun s amount => amount ≤ 6 * s.capPay }

/-- No amount meets both once the completed years times the net pay exceed eighteen of the pays
st. 3 counts. -/
theorem no_amount_of_long_service (s : Case) (h : 18 * s.capPay < s.completedYears * s.netPay) :
    ∀ amount, ¬ (s.completedYears * s.netPay ≤ 3 * amount ∧ amount ≤ 6 * s.capPay) := by
  intro amount ⟨h₁, h₂⟩
  generalize s.completedYears * s.netPay = p at h h₁
  omega

theorem applies_of_due {n : Norm Case Nat} (hn : n.exceptions = [otherBenefit]) {s : Case}
    (hs : n.scope s) (hb : s.otherBenefitAgreed = false) : n.applies s := by
  refine ⟨hs, fun e he heh => ?_⟩
  rw [hn] at he
  have : e = otherBenefit := List.mem_singleton.mp he
  subst this
  have : s.otherBenefitAgreed = true := heh
  rw [hb] at this
  cases this

/-- The two norms collide for every worker owed severance, with no other benefit agreed, whose
completed years times net pay exceed eighteen of the pays st. 3 counts. -/
theorem collide_of (s : Case) (hs : severanceDue s) (hb : s.otherBenefitAgreed = false)
    (h : 18 * s.capPay < s.completedYears * s.netPay) : Collide floor cap s :=
  ⟨applies_of_due rfl hs hb, applies_of_due rfl hs hb, no_amount_of_long_service s h⟩

/-- On the reading that st. 3 counts net pay, as st. 2 does, the norms collide for every worker owed
severance with more than 18 completed years and a positive pay. -/
theorem collide_net (s : Case) (hs : severanceDue s) (hb : s.otherBenefitAgreed = false)
    (hnet : s.capPay = s.netPay) (hy : 18 < s.completedYears) (hp : 0 < s.netPay) :
    Collide floor cap s := by
  refine collide_of s hs hb ?_
  rw [hnet]
  exact Nat.mul_lt_mul_of_pos_right hy hp

/-- Witness: a worker employed for an indefinite term with 40 completed years of continuous work with
the employer, dismissed for redundancy (čl. 179 st. 1 t. 3, which st. 1 does not exclude), average net
pay 1 200 KM and average gross pay 1 900 KM, no other benefit agreed. St. 2 requires at least
40 × 1 200 / 3 = 16 000 KM; st. 3 allows at most 6 × 1 900 = 11 400 KM, even counted in gross pay. -/
def witness : Case :=
  { indefinite := true, dismissedByEmployer := true, ground := .redundancy, continuousYears := 40,
    completedYears := 40, netPay := 1200, capPay := 1900, otherBenefitAgreed := false }

theorem collide : Collide floor cap witness :=
  collide_of witness ⟨rfl, rfl, by decide, rfl⟩ rfl (by decide)

/-- The collision is genuine: the two paragraphs of one act have the same scope and neither says it
prevails, so no rule decides between them. -/
theorem conflict : GenuineConflict floor cap :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h)
      (fun _ h => h)⟩

end BihLaw.Findings.Bih0057
