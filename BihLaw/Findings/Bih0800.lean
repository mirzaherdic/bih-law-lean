import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0800: Appeal against a decision of the cantonal health inspector of the Županija Zapadnohercegovačka taken under federal law: made to the cantonal Ministry, whose decision is final (ŽZH Zakon o zdravstvenoj zaštiti čl. 172 st. 1, 3) vs decided by the director of the Federal Inspection Administration (FBiH Zakon o inspekcijama čl. 137 st. 2; FBiH Zakon o zdravstvenoj zaštiti čl. 202 st. 1; also Zakon o upravnom postupku čl. 224 st. 4)

Formalized in MH-2661. Cantonal law: Narodne novine Županije Zapadnohercegovačke 3/13, 21/17, 23/20, 19/22 (the three amending laws
applied in `corpus/`, no official consolidation; none touched čl. 172). Federal laws: Zakon o inspekcijama ("ZI") 73/14 with the judgment
U-1/15 (19/17), which did not touch čl. 137; Zakon o zdravstvenoj zaštiti ("FZZ") 46/10, 75/13; Zakon o upravnom postupku ("ZUP") 2/98,
48/99, 61/22. All govern together from the entry into force of the ZI in September 2014 (čl. 180).

**Both govern.** FZZ čl. 194 st. 2 and 3 give health inspection to federal and cantonal health inspectors, the cantonal one in
institutions of a canton, a municipality or a private person and in private practice; čl. 199 st. 1 tač. 1 and st. 3 give the inspector the
power used in the witness. The cantonal law gives the same tasks to the 'Županijski zdravstveni inspektor' (čl. 164 st. 2, 3), supervising
the application of 'zakona, drugih propisa i općih akata' (st. 1) without a limit to the canton's own. Its čl. 172 st. 1 makes no
difference by the law applied. ZI čl. 137 st. 2 names the cantonal inspector. FZZ is a federal law, so the doubt of BIH-1149 and BIH-1188
about 'propisi BiH' does not arise; nor does theirs about inspections organised otherwise (ZI čl. 6 st. 1), since the canton's health
inspection is part of its general inspection administration (ŽZH Zakon o inspekcijama čl. 18, 36 tač. o, 50).

**No clause orders them.** Cantonal čl. 170 has the inspector apply 'shodno' the inspection regulations of the canton and of the Federation
and those on administrative procedure 'glede vođenja zdravstveno-inspekcijskog nadzora': it is about how supervision is carried out, and
čl. 172, an express rule of the same act, names the appellate body; it is not read as a clause čl. 172 yields to. That is an inference:
`settled_if_yielding` shows that the pair would be settled for the federal rule on the other reading. ZI čl. 137 st. 2, unlike st. 1 and
3, has no proviso. Two legal orders: `unsettled_of_order_ne`. No constitutional priority clause is encoded.

**Which federal text.** ZI čl. 178 st. 3 ended the federal laws 'u dijelu koji regulira jedinstveni postupak i procesne radnje inspekcijskog
nadzora'. Whether FZZ čl. 202 st. 1 is such a part is left open, so the main theorem rests on ZI čl. 137 st. 2; `conflict_health_law` and
`conflict_zup` are the same collision with the two others.
-/

namespace BihLaw.Findings.Bih0800

/-- A decision ('rješenje') of a health inspector in the Županija Zapadnohercegovačka. -/
structure Decision where
  /-- Made by the 'Županijski zdravstveni inspektor' (cantonal čl. 164 st. 2), a cantonal health inspector in the sense of FZZ čl. 194
  and a cantonal inspector in the sense of the ZI; not by a federal health inspector (cantonal čl. 172 st. 2). -/
  cantonalHealthInspector : Bool
  /-- Made under a federal law or other federal regulation. -/
  underFederalLaw : Bool
  /-- Made under a regulation of BiH. -/
  underStateLaw : Bool
  /-- An appeal was made within eight days of receipt: the period of cantonal čl. 172 st. 1 and of FZZ čl. 202 st. 1 alike. -/
  appealedInTime : Bool
  deriving Repr

/-- The body that decides the appeal. -/
inductive Body where
  /-- 'Ministarstvo' of cantonal čl. 172 st. 1, which st. 2 sets apart from the 'Federalno ministarstvo'. -/
  | cantonalMinistry
  /-- The director of the Federalna uprava za inspekcijske poslove. -/
  | federalDirector
  | otherFederalBody
  | other
  deriving DecidableEq, Repr

/-- The body is a federal one ('federalni organ uprave'). -/
def Body.Federal : Body → Prop
  | .federalDirector | .otherFederalBody => True
  | _ => False

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Zapadnohercegovačke 3/13, 21/17, 23/20, 19/22", article }

def ziSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o inspekcijama Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article }

def fzzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

def zupSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- Cantonal čl. 172 st. 1: 'Protiv rješenja Županijskog zdravstvenog inspektora dopuštena je žalba koja se podnosi Ministarstvu u roku od
osam dana od dana prijema rješenja.' St. 3: 'Rješenje Ministarstva donijeto po žalbi protiv rješenja Županijskog zdravstvenog inspektora je
konačno u upravnome postupku …'. Conditions: an appeal in time against a decision of the cantonal health inspector, whatever law it
applies. Compliant: the cantonal Ministry decides it. -/
def ministryDecides : Norm Decision Body :=
  { source := cantonSource "čl. 172 st. 1, 3"
    scope := fun d => d.cantonalHealthInspector = true ∧ d.appealedInTime = true
    deontic := .duty fun _ b => b = .cantonalMinistry }

/-- ZI čl. 137 st. 2: 'O žalbi na rješenje i zaključak kantonalnog inspektora koje je doneseno po federalnim ili propisima BiH rješava
direktor Federalne uprave.' Conditions: an appeal against a cantonal inspector's decision made under federal regulations or those of BiH.
Compliant: the director of the Federal Administration decides it. -/
def directorDecides : Norm Decision Body :=
  { source := ziSource "čl. 137 st. 2"
    scope := fun d => d.cantonalHealthInspector = true ∧ (d.underFederalLaw = true ∨ d.underStateLaw = true) ∧ d.appealedInTime = true
    deontic := .duty fun _ b => b = .federalDirector }

/-- FZZ čl. 202 st. 1: 'Protiv rješenja kantonalnog zdravstvenog inspektora dopuštena je žalba koja se podnosi direktoru Federalne uprave za
inspekcijske poslove u roku od osam dana od dana prijema rješenja.' Conditions: an appeal in time against a decision of a cantonal health
inspector. Compliant: the director decides it. -/
def directorDecidesHealth : Norm Decision Body :=
  { source := fzzSource "čl. 202 st. 1"
    scope := fun d => d.cantonalHealthInspector = true ∧ d.appealedInTime = true
    deontic := .duty fun _ b => b = .federalDirector }

/-- ZUP čl. 224 st. 4: 'O žalbi protiv prvostepenih rješenja kantonalnih organa uprave i kantonalnih ustanova donesenih na osnovu federalnih
zakona i drugih federalnih propisa rješavaju nadležni federalni organ uprave odnosno federalna ustanova iz odgovarajuće upravne oblasti.'
Conditions: an appeal against a cantonal body's decision under federal law (not state law). Compliant: a federal body decides it. -/
def federalBodyDecides : Norm Decision Body :=
  { source := zupSource "čl. 224 st. 4"
    scope := fun d => d.cantonalHealthInspector = true ∧ d.underFederalLaw = true ∧ d.appealedInTime = true
    deontic := .duty fun _ b => b.Federal }

/-- Every decision of the cantonal health inspector under federal or state law that is appealed in time. -/
theorem collide_of (d : Decision) (hi : d.cantonalHealthInspector = true) (hf : d.underFederalLaw = true ∨ d.underStateLaw = true)
    (ha : d.appealedInTime = true) : Collide ministryDecides directorDecides d :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hi, ha⟩, Norm.applies_of_no_exceptions rfl ⟨hi, hf, ha⟩,
    fun _ ⟨h1, h2⟩ => Body.noConfusion (h1.symm.trans h2)⟩

/-- In 2027 the cantonal health inspector finds a doctor in a private practice in Široki Brijeg working without a licence of the chamber and
forbids the work under FZZ čl. 199 st. 1 tač. 1 and st. 3. The doctor appeals within eight days. -/
def witness : Decision :=
  { cantonalHealthInspector := true, underFederalLaw := true, underStateLaw := false, appealedInTime := true }

/-- Under cantonal čl. 172 the cantonal Ministry decides the witness's appeal, and finally; under ZI čl. 137 st. 2 the director of the
Federal Administration decides it, because the inspector, a cantonal one, applied a federal law. One appeal cannot be decided by both as
the one second-instance body. The norms are of two legal orders and neither yields. -/
theorem conflict : GenuineConflict ministryDecides directorDecides :=
  ⟨witness, collide_of witness rfl (.inl rfl) rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same appeal under FZZ čl. 202 st. 1 (if ZI čl. 178 st. 3 left it in force). -/
theorem conflict_health_law : GenuineConflict ministryDecides directorDecidesHealth :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ ⟨h1, h2⟩ => Body.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same appeal under ZUP čl. 224 st. 4: a federal body decides it, not the cantonal Ministry. -/
theorem conflict_zup : GenuineConflict ministryDecides federalBodyDecides :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun b ⟨h1, h2⟩ => by
      have e : b = Body.cantonalMinistry := h1
      subst e
      exact h2⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: the federal provisions agree with each other; the director meets all three. -/
theorem federal_texts_agree (d : Decision) :
    ¬ Collide directorDecides directorDecidesHealth d ∧ ¬ Collide directorDecides federalBodyDecides d :=
  ⟨fun ⟨_, _, h⟩ => h .federalDirector ⟨rfl, rfl⟩, fun ⟨_, _, h⟩ => h .federalDirector ⟨rfl, trivial⟩⟩

/-- Control: a decision under cantonal law alone is outside ZI čl. 137 st. 2 (and ZUP čl. 224 st. 1 leaves it to the canton). -/
theorem no_collision_cantonal_law (d : Decision) (hf : d.underFederalLaw = false) (hs : d.underStateLaw = false) :
    ¬ Collide ministryDecides directorDecides d := by
  intro ⟨_, hb, _⟩
  rcases hb.1.2.1 with h | h
  · exact Bool.noConfusion (hf.symm.trans h)
  · exact Bool.noConfusion (hs.symm.trans h)

/-- The reading not taken: cantonal čl. 170 as a clause by which čl. 172 gives way to the federal inspection law. -/
def ministryDecidesYielding : Norm Decision Body :=
  { ministryDecides with yields := fun src => src.act = "Zakon o inspekcijama Federacije Bosne i Hercegovine" }

/-- Control: on that reading the pair is settled for the federal director, and nothing is left of the conflict. -/
theorem settled_if_yielding : Settled directorDecides ministryDecidesYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Jurisdiction.noConfusion h.1
  | posterior => exact Jurisdiction.noConfusion h.1
  | superior =>
    rcases h.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact Jurisdiction.noConfusion h
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih0800
