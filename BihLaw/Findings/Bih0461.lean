import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0461: the appeal against a decision of the county health inspector of Županija Posavska taken under federal law: decided by the cantonal Ministry (ŽP Zakon o zdravstvenoj zaštiti čl. 108c, inserted by 7/26) vs by the director of the Federal Inspection Administration (Zakon o inspekcijama FBiH čl. 137 st. 2; FBiH Zakon o zdravstvenoj zaštiti čl. 202 st. 1)

Županija Posavska: Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26; 6/03 with the
three amending laws applied in `corpus/`, not an official consolidation). Federation: Zakon o inspekcijama Federacije
Bosne i Hercegovine (Službene novine Federacije BiH 73/14, with the judgment U-1/15 of the Constitutional Court of the
Federation, 19/17, which annulled čl. 37 and čl. 44 st. 1 and 3 only) and Zakon o zdravstvenoj zaštiti (46/10, 75/13).
Formalized in MH-588.

Dates. Cantonal čl. 108c was inserted by 7/26 čl. 25 (issue of 5 June 2026; in force on the eighth day after
publication, 7/26 čl. 29: 13 June 2026). The Zakon o inspekcijama is in force from the day after its publication in 73/14
(čl. 180; 10 September 2014), and čl. 137 is not touched by U-1/15 or by any amending act (none in the act lists to
2026). The federal health law čl. 202 is the text of 46/10. All govern together from 13 June 2026; the witness is a
decision of later in 2026.

Which law binds the county inspector. The federal health law governs health inspection in the whole Federation (čl. 1)
and gives it to 'federalni i kantonalni zdravstveni inspektori' (čl. 194 st. 2); the cantonal inspector supervises
institutions founded by the canton, a municipality or a private person, and private practice (čl. 194 st. 3), with
powers the federal law itself gives (čl. 198, čl. 199, e.g. st. 1 tač. 1 'zabraniti rad zdravstvenom radniku koji nema
licencu izdatu od nadležne komore'). The Zakon o inspekcijama sets the single inspection procedure in the Federation and
the relations between the Federal Administration and the cantonal inspection bodies (čl. 1); the Federal Administration
'rješava o žalbama na rješenja kantonalnih inspektora donesenih na osnovu federalnih propisa' (čl. 18 tač. 19), and its
decision on such an appeal is final (čl. 139). The cantonal law itself says that health inspection is done 'sukladno
odredbama ovog i Federalnog zakona o zdravstvenoj zaštiti' (čl. 105 st. 1) and that its inspectors 'primjenjuju važeće
propise o inspekcijama i upravnom postupku' (čl. 104 st. 5). So a decision of the county health inspector taken under the
federal health law is under both texts.

The norms.
* Cantonal čl. 108c st. 1: 'Protiv rješenja županijskog zdravstvenog inspektora dopuštena je žalba koja se podnosi
  Ministarstvu u roku od osam dana od dana prijema rješenja.' St. 2: 'Rješenje ministarstva doneseno po žalbi protiv
  rješenja zdravstvenog inspektora je konačno u upravnom postupku …'. 'Ministarstvo' is the Ministarstvo zdravstva i
  socijalne politike Županije (čl. 4 st. 3).
* Zakon o inspekcijama čl. 137 st. 2: 'O žalbi na rješenje i zaključak kantonalnog inspektora koje je doneseno po
  federalnim ili propisima BiH rješava direktor Federalne uprave.' Unlike st. 1 and 3 it has no 'ako … posebnim … zakonom
  nije drugačije određeno'.
* Federal health law čl. 202 st. 1: 'Protiv rješenja kantonalnog zdravstvenog inspektora dopuštena je žalba koja se
  podnosi direktoru Federalne uprave za inspekcijske poslove u roku od osam dana od dana prijema rješenja.' Zakon o
  inspekcijama čl. 178 st. 3 ends 'svi federalni zakoni u dijelu koji regulira jedinstveni postupak i procesne radnje
  inspekcijskog nadzora'; whether čl. 202 st. 1 is such a part is left open. It says the same as čl. 137 st. 2 for
  decisions under federal law, so the main theorem rests on čl. 137 st. 2 and `conflict_health_law` on čl. 202 st. 1.

Modelling choices.
* Situation: a decision (rješenje) of the county health inspector of Županija Posavska, a cantonal inspector in the
  sense of the federal laws; whether it was taken under federal (or BiH) regulations; whether it is appealed.
  Conduct: the body that decides the appeal.
* Both texts fix one second-instance body, so each is a duty on the conduct: the appeal is decided by the body it
  names. The kind is `duty_conflict` (it was recorded as a `permission_conflict`; the duty reading is the narrower one
  the texts give: 'podnosi se Ministarstvu' and 'Rješenje ministarstva doneseno po žalbi … je konačno', 'rješava direktor
  Federalne uprave').
* Neither cantonal čl. 104 st. 5 nor čl. 105 st. 1 is read as a clause čl. 108c yields to: they name the regulations the
  inspectors apply, not the appellate body, and čl. 108c, a later and express provision of the same act, names it.
  `yields` stays unset on all norms. No constitutional priority clause is encoded (`outranks` unset).
* For decisions taken purely under cantonal regulations the Zakon o inspekcijama is silent (čl. 137 st. 2 names only
  federal and BiH regulations); only the older health law's čl. 202 st. 1 would then collide. That case is not the
  claim (`no_collision_cantonal_regulation`).
* Two legal orders, neither yields: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0461

open BihLaw

/-- A decision (rješenje) of a health inspector of Županija Posavska. -/
structure Decision where
  /-- Taken by the county health inspector ('županijski zdravstveni inspektor', cantonal law čl. 104 st. 2), a
  cantonal health inspector in the sense of the federal laws. -/
  countyHealthInspector : Bool
  /-- Taken under federal or BiH regulations (Zakon o inspekcijama čl. 137 st. 2), e.g. federal health law čl. 199. -/
  underFederalRegulations : Bool
  /-- An appeal is lodged against it. -/
  appealed : Bool
  deriving Repr

/-- The bodies that could decide the appeal. -/
inductive Body where
  /-- The Ministarstvo zdravstva i socijalne politike Županije (cantonal law čl. 4 st. 3, čl. 108c). -/
  | cantonalMinistry
  /-- The director of the Federalna uprava za inspekcijske poslove. -/
  | federalDirector
  | other
  deriving DecidableEq, Repr

/-- Who decides the appeal. -/
structure Handling where
  decidedBy : Body
  deriving DecidableEq, Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

def inspectionsSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o inspekcijama Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article }

def healthSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Cantonal law čl. 108c st. 1: "Protiv rješenja županijskog zdravstvenog inspektora dopuštena je žalba koja se
podnosi Ministarstvu u roku od osam dana od dana prijema rješenja.", with st. 2: "Rješenje ministarstva doneseno po žalbi
protiv rješenja zdravstvenog inspektora je konačno u upravnom postupku …".

Conditions encoded: an appeal against a decision of the county health inspector. Compliant: the cantonal Ministry
decides it. -/
def cantonalAppeal : Norm Decision Handling :=
  { source := cantonSrc "čl. 108c st. 1"
    scope := fun d => d.countyHealthInspector = true ∧ d.appealed = true
    deontic := .duty fun _ h => h.decidedBy = .cantonalMinistry }

/-- Zakon o inspekcijama čl. 137 st. 2: "O žalbi na rješenje i zaključak kantonalnog inspektora koje je doneseno po
federalnim ili propisima BiH rješava direktor Federalne uprave."

Conditions encoded: an appeal against a decision of a cantonal inspector taken under federal or BiH regulations.
Compliant: the director of the Federal Administration decides it. -/
def federalAppeal : Norm Decision Handling :=
  { source := inspectionsSrc "čl. 137 st. 2"
    scope := fun d => d.countyHealthInspector = true ∧ d.underFederalRegulations = true ∧ d.appealed = true
    deontic := .duty fun _ h => h.decidedBy = .federalDirector }

/-- Federal health law čl. 202 st. 1: "Protiv rješenja kantonalnog zdravstvenog inspektora dopuštena je žalba koja se
podnosi direktoru Federalne uprave za inspekcijske poslove u roku od osam dana od dana prijema rješenja."

Conditions encoded: an appeal against a decision of a cantonal health inspector. Compliant: the director decides it. -/
def healthLawAppeal : Norm Decision Handling :=
  { source := healthSrc "čl. 202 st. 1"
    scope := fun d => d.countyHealthInspector = true ∧ d.appealed = true
    deontic := .duty fun _ h => h.decidedBy = .federalDirector }

/-- Witness: an appealed decision of the county health inspector under federal health law čl. 199 st. 1 tač. 1. -/
def witness : Decision := { countyHealthInspector := true, underFederalRegulations := true, appealed := true }

theorem collide_of (d : Decision) (hi : d.countyHealthInspector = true) (hf : d.underFederalRegulations = true)
    (ha : d.appealed = true) : Collide cantonalAppeal federalAppeal d :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hi, ha⟩, Norm.applies_of_no_exceptions rfl ⟨hi, hf, ha⟩,
    fun _ ⟨h1, h2⟩ => by
      have e : Body.cantonalMinistry = Body.federalDirector := h1.symm.trans h2
      exact Body.noConfusion e⟩

theorem collide : Collide cantonalAppeal federalAppeal witness := collide_of witness rfl rfl rfl

/-- The witness in words: in the autumn of 2026 the county health inspector of Županija Posavska finds a doctor in a
private practice in Orašje working without a licence of the chamber and, under federal health law čl. 199 st. 1 tač. 1
and st. 3, forbids him to work. The doctor appeals within eight days. Under cantonal čl. 108c the appeal goes to the
cantonal Ministry, whose decision is final; under Zakon o inspekcijama čl. 137 st. 2 the director of the Federal
Administration decides it. One appeal cannot be decided by both as the one second-instance body. The norms are of two
legal orders and neither yields, so no reconciling rule decides. -/
theorem conflict : GenuineConflict cantonalAppeal federalAppeal :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same collision with the federal health law čl. 202 st. 1 (if it still governs after Zakon o inspekcijama
čl. 178 st. 3). -/
theorem conflict_health_law : GenuineConflict cantonalAppeal healthLawAppeal :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ ⟨h1, h2⟩ => by
      have e : Body.cantonalMinistry = Body.federalDirector := h1.symm.trans h2
      exact Body.noConfusion e⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: within federal law the two texts agree: wherever both govern, the director decides under both. -/
theorem federal_texts_agree (d : Decision) : ¬ Collide federalAppeal healthLawAppeal d :=
  fun ⟨_, _, h⟩ => h ⟨.federalDirector⟩ ⟨rfl, rfl⟩

/-- Control: a decision taken only under cantonal regulations is outside Zakon o inspekcijama čl. 137 st. 2. -/
theorem no_collision_cantonal_regulation (d : Decision) (h : d.underFederalRegulations = false) :
    ¬ Collide cantonalAppeal federalAppeal d := by
  intro ⟨_, ⟨⟨_, hf, _⟩, _⟩, _⟩
  rw [h] at hf
  exact Bool.noConfusion hf

/-- Control: no appeal, no collision. -/
theorem no_collision_unappealed (d : Decision) (h : d.appealed = false) : ¬ Collide cantonalAppeal federalAppeal d := by
  intro ⟨⟨⟨_, ha⟩, _⟩, _⟩
  rw [h] at ha
  exact Bool.noConfusion ha

end BihLaw.Findings.Bih0461
