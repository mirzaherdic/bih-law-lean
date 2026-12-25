import BihLaw.Findings.Bih1672CrossCheck

/-!
# BIH-1673, cross-check (MH-1502)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

For a health care institution the health care law asks the founder to enclose **an opinion** on whether the founding is
justified (čl. 56); for a private practice both laws ask for a **positive** one (čl. 162 st. 1 tač. 9; Zakon o
apotekarskoj djelatnosti čl. 20 st. 1 tač. 9). The rulebook asks for a positive opinion for the institution too. The
question is whether the minister may find the conditions met when the opinion enclosed is unfavourable.
-/

namespace BihLaw.Findings.Bih1673CrossCheck

open BihLaw.Findings.Bih1672CrossCheck

/-- A verification request before the cantonal ministry. -/
structure Request where
  founding : Founding
  enclosed : Enclosed
  /-- Zakon o apotekarskoj djelatnosti čl. 12 st. 1 tač. 1: qualified staff -/
  staff : Bool
  /-- tač. 2: 'odgovarajući prostor i opremu' -/
  spaceAndEquipment : Bool
  /-- tač. 3: medicines and medical devices in the kinds and amounts needed -/
  stock : Bool
  /-- tač. 4: a system of safety standards (asked for only once AKAZ has defined them, čl. 72 st. 1) -/
  safetyStandards : Bool
  /-- tač. 5: a system of pharmaceutical waste management -/
  wasteManagement : Bool
  /-- tač. 6: 'zadovoljene geografske i demografske kriterije' -/
  geographicDemographic : Bool

/-- What the minister decides on the request. -/
inductive Decision where
  /-- 'rješenje kojim se utvrđuje ispunjenost uvjeta' -/
  | conditionsMet
  /-- the request is refused or not taken further -/
  | refused
  deriving DecidableEq

/-- The conditions the law sets for a pharmacy that is an institution (Zakon o apotekarskoj djelatnosti čl. 12 st. 1
tač. 1 to 6, 'ako ispunjava uslove propisane ovim zakonom, i to'). They include no opinion. Those of čl. 55 st. 1 of the
health care law are the same kinds; for a pharmacy the special list stands (čl. 13). -/
def StatutoryConditions (r : Request) : Prop :=
  r.staff = true ∧ r.spaceAndEquipment = true ∧ r.stock = true ∧ r.safetyStandards = true ∧
    r.wasteManagement = true ∧ r.geographicDemographic = true

/-- Health care law čl. 56 st. 1 and 2: both opinions enclosed, whatever they say. -/
def OpinionsEnclosed (r : Request) : Prop :=
  r.enclosed.institute ≠ .notEnclosed ∧ r.enclosed.chamber ≠ .notEnclosed

/-- Health care law čl. 57 st. 1: 'Zdravstvena ustanova može obavljati zdravstvenu djelatnost, ako nadležno
ministarstvo zdravstva rješenjem utvrdi da su ispunjeni uslovi propisani zakonom'; st. 3: for the institutions of
čl. 53 st. 4, 5 and 6 (a pharmacy of a canton, a municipality or a person) 'rješenjem utvrđuje nadležni kantonalni
ministar'. The conditions are those 'propisani zakonom'. The opinions are put in the scope, so that nothing the law
asks is left out. The rule reaches a pharmacy directly (čl. 92) and by čl. 13 of the pharmacy law, 'ako drugačije nije
uređeno ovim zakonom': it yields to that law only. -/
def lawLetsMinisterFind : Norm Request Decision where
  source := healthSource "čl. 57 st. 1; čl. 57 st. 3; čl. 56 st. 1"
  enacted := healthInForce
  scope r := r.founding.form = .institution ∧ StatutoryConditions r ∧ OpinionsEnclosed r
  yields src := src.act = pharmacyAct ∧ src.rank = .law
  deontic := .permission fun _ d => d = .conditionsMet

/-- Rulebook čl. 41 st. 2 (al. 16 'pozitivno mišljenje nadležne farmaceutske komore', al. 17 'pozitivno mišljenje zavoda
za javno zdravstvo kantona … samo u slučaju osnivanja apoteke kao javno-zdravstvene ustanove') with čl. 45 st. 1 (the
commission is appointed 'Po prijemu uredno dokumentiranih zahtjeva iz čl. 41, 42. i 43.') and čl. 46 st. 1 ('Na osnovu
podnijetog dokumentiranog zahtjeva' the ministry finds the conditions met 'ili donosi rješenje kojim se zahtjev odbija
ukoliko je isti neosnovan'): without the listed documents the finding may not be made. -/
def rulebookAsksPositive : Norm Request Decision where
  source := rulebookSource "čl. 41 st. 2; čl. 45 st. 1; čl. 46 st. 1"
  enacted := rulebookInForce
  scope r := r.founding.form = .institution
  exceptions := [{ source := rulebookSource "čl. 52", holds := fun r => earlierRequests.holds r.founding }]
  deontic := .duty fun r d => d = .conditionsMet → CompleteByRulebook r.founding r.enclosed

/-- A private person's pharmacy that meets every condition of the law, with these two opinions enclosed. -/
def request (institute chamber : Opinion) : Request where
  founding := privateFounding
  enclosed := ⟨institute, chamber, true⟩
  staff := true
  spaceAndEquipment := true
  stock := true
  safetyStandards := true
  wasteManagement := true
  geographicDemographic := true

/-- **Witness**: a private person founds a pharmacy as an institution; it meets all six conditions of the law, every
other document is there, the institute's opinion is favourable and the chamber's is not. By čl. 57 the cantonal
minister may find the conditions met; by the rulebook the request lacks a listed document and that finding may not be
made. A bylaw against a law, and the law yields to no bylaw. -/
theorem conflict : GenuineConflict lawLetsMinisterFind rulebookAsksPositive := by
  refine ⟨request .favourable .unfavourable, ⟨Norm.applies_of_no_exceptions rfl ?_, ⟨rfl, ?_⟩, .conditionsMet, rfl, ?_⟩,
    unsettled_of_rank_ne (by decide) ?_ id⟩
  · exact ⟨rfl, by simp [StatutoryConditions, request], by simp [OpinionsEnclosed, request]⟩
  · simp [rulebookAsksPositive, earlierRequests, request, privateFounding, rulebookInForce]
  · intro h
    exact absurd (h rfl).2.1 (by decide)
  · intro h
    exact absurd h.2 (by decide)

/-- The same for a public pharmacy with an unfavourable opinion of the institute only. -/
theorem collide_public_institute :
    Collide lawLetsMinisterFind rulebookAsksPositive
      { request .unfavourable .favourable with founding := ⟨.institution, .municipality, 20240301⟩ } := by
  refine ⟨Norm.applies_of_no_exceptions rfl ?_, ⟨rfl, ?_⟩, .conditionsMet, rfl, ?_⟩
  · exact ⟨rfl, by simp [StatutoryConditions, request], by simp [OpinionsEnclosed, request]⟩
  · simp [rulebookAsksPositive, earlierRequests, rulebookInForce]
  · intro h
    exact absurd ((h rfl).2.2 (Or.inr rfl)) (by decide)

/-- Control: with favourable opinions and the other documents nothing collides, whoever the founder is. -/
theorem no_collision_if_favourable (r : Request) (hi : r.enclosed.institute = .favourable)
    (hc : r.enclosed.chamber = .favourable) (ho : r.enclosed.otherDocuments = true) :
    ¬ Collide lawLetsMinisterFind rulebookAsksPositive r := by
  intro ⟨_, _, _, _, hn⟩
  exact hn fun _ => ⟨ho, hc, fun _ => hi⟩

/-- Control on the reading of čl. 56: if 'mišljenje o opravdanosti osnivanja' meant an opinion that finds the founding
justified, the law itself would ask for a favourable one and the rulebook's request would follow. The laws write
'pozitivno mišljenje' where they mean that (čl. 134 st. 3, čl. 162 st. 1 tač. 9; Zakon o apotekarskoj djelatnosti čl. 20
st. 1 tač. 9), so this is not the reading taken. -/
def lawIfOpinionMustBeFavourable : Norm Request Decision :=
  { lawLetsMinisterFind with
    scope := fun r => lawLetsMinisterFind.scope r ∧ r.enclosed.institute = .favourable ∧
      r.enclosed.chamber = .favourable }

theorem no_collision_if_opinion_must_be_favourable (r : Request) (ho : r.enclosed.otherDocuments = true) :
    ¬ Collide lawIfOpinionMustBeFavourable rulebookAsksPositive r := by
  intro ⟨ha, _, _, _, hn⟩
  exact hn fun _ => ⟨ho, ha.1.2.2, fun _ => ha.1.2.1⟩

end BihLaw.Findings.Bih1673CrossCheck
