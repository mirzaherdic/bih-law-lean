import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0879: an autopsy is performed when epidemiological, sanitary or other medical reasons require it (HBŽ Zakon o zdravstvenoj zaštiti čl. 121 st. 2 alineja 2) vs the director may decide at the family's request that none is done, with that ground missing from the list of autopsies that must be done (čl. 122 st. 1 and 2)

Kanton 10: Zakon o zdravstvenoj zaštiti (Narodne novine Hercegbosanske županije 11/05, 10/22; 11/05 with 10/22 applied in
`corpus/`, not an official consolidation; 10/22 changes only čl. 43–46, so these are the 11/05 texts). Formalized in
MH-830.

The texts.
* Čl. 121 st. 1: 'Radi utvrđivanja uzroka smrti provodi se obdukcija tijela umrlog.' St. 2: 'Obdukcija se provodi: - kad
  postoji sumnja ili je očito da je smrt uzrokovana krivičnim djelom …; - kada je to potrebno radi zaštite zdravlja
  građana, odnosno kada to zahtijevaju epidemiološki, sanitarni i drugi stručni medicinski razlozi; - kada zahtjev za
  obdukciju postavi obitelj umrlog građanina; - kada građani umru u zdravstvenoj ustanovi.' St. 3 charges the autopsy of
  'točke 2.' to the payer of the deceased's treatment.
* Čl. 122 st. 1: 'Kada je građanin umro u zdravstvenoj ustanovi ravnatelj, na zahtjev osobe iz uže obitelji, odnosno
  staratelja umrlog građanina, može odlučiti da se obdukcija ne provodi.' St. 2: 'Obdukcija se mora provesti: - ako se radi
  o neprirodnoj ili nagloj smrti; - ako smrt nastupi tijekom dijagnostičkog ili terapeutskog zahvata, i - ako to izričito
  zahtijeva doktor medicine koji je liječio umrloga.'

Readings.
* 'Obdukcija se provodi' is a duty (st. 3 assigns its cost). Čl. 127 st. 1 alineja 13 fines only the autopsy of čl. 122
  st. 2; an unsanctioned duty is still a duty.
* Čl. 122 st. 2 limits the waiver of st. 1, though it lacks the federal twin's 'Izuzetno od stava 1.': an autopsy that
  'must' be done cannot be waived. Each of its three points suffices alone; the 'i' before the last ends the list (read as
  joining them, the exception would be narrower and the waiver wider).
* Not taken: st. 2 as the complete list of the autopsies that are mandatory for deaths in institutions, so that the ground
  of čl. 121 st. 2 alineja 2 yields to the waiver there. The act does not say so; the doubt is in `explanation`.

Why no reconciling rule decides. One act, so *lex posterior* does not order the norms; no clause orders them. The waiver
is special as to place, the duty as to reason. The waiver reaches every institutional death, for which alineja 4 calls for
an autopsy whatever the reason; the duty reaches deaths outside institutions. The scopes cross
(`unsettled_within_act_of_incomparable`). Against alineja 4 itself the waiver is special and settles the matter
(`waiver_settles_alineja4`): that is not the claim.

Modelling choices. The medical need is an `OpenTerm` over the medical facts of the death, not over where the person died or
who asked for what. Conduct: whether the autopsy is performed.
-/

namespace BihLaw.Findings.Bih0879

open BihLaw

/-- The medical facts the determination of the need for an autopsy weighs. No norm tests them directly. -/
structure Medical where
  /-- A suspected infectious disease whose confirmation the public health institute needs. -/
  suspectedInfection : Bool
  deriving Repr

/-- A death and the requests made about the autopsy. -/
structure Death where
  medical : Medical
  /-- Čl. 122 st. 1: 'umro u zdravstvenoj ustanovi'. -/
  inInstitution : Bool
  /-- Čl. 122 st. 1: a person of the close family, or the guardian, asked that no autopsy be performed. -/
  familyAskedWaiver : Bool
  /-- Čl. 122 st. 2 alineja 1: 'neprirodnoj ili nagloj smrti'. -/
  unnaturalOrSudden : Bool
  /-- Čl. 122 st. 2 alineja 2: 'tijekom dijagnostičkog ili terapeutskog zahvata'. -/
  duringIntervention : Bool
  /-- Čl. 122 st. 2 alineja 3: 'ako to izričito zahtijeva doktor medicine koji je liječio umrloga'. -/
  treatingDoctorDemands : Bool
  deriving Repr

/-- Whether the autopsy is performed. -/
inductive Autopsy where
  | performed
  | notPerformed
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article }

/-- Čl. 121 st. 2 alineja 2, the condition. -/
def publicHealthReasons : OpenTerm Medical :=
  { term := "kada je to potrebno radi zaštite zdravlja građana, odnosno kada to zahtijevaju epidemiološki, sanitarni i drugi stručni medicinski razlozi"
    source := src "čl. 121 st. 2 alineja 2"
    decidedBy := "the doctor establishing the cause of death and the competent epidemiological service, under the inspection's and the courts' review"
    why := "a professional medical judgment; the law gives no criteria for when the protection of health or epidemiological, sanitary or other medical reasons require an autopsy" }

/-- Čl. 122 st. 2: "Obdukcija se mora provesti: …", three cases, each enough. -/
def mandatoryList : Exception Death :=
  { source := src "čl. 122 st. 2"
    holds := fun d => d.unnaturalOrSudden = true ∨ d.duringIntervention = true ∨ d.treatingDoctorDemands = true }

/-- Čl. 121 st. 2 alineja 2: "Obdukcija se provodi: … kada je to potrebno radi zaštite zdravlja građana, odnosno kada to
zahtijevaju epidemiološki, sanitarni i drugi stručni medicinski razlozi;".

Conditions encoded: the open term holds. Compliant: the autopsy is performed. -/
def autopsyForPublicHealth : Norm Death Autopsy :=
  { source := src "čl. 121 st. 2 alineja 2"
    scope := fun d => publicHealthReasons.Holds d.medical
    deontic := .duty fun _ a => a = .performed }

/-- Čl. 122 st. 1: "Kada je građanin umro u zdravstvenoj ustanovi ravnatelj, na zahtjev osobe iz uže obitelji, odnosno
staratelja umrlog građanina, može odlučiti da se obdukcija ne provodi."

Conditions encoded: a death in a health institution; a request of the close family or the guardian. Exception: the list of
st. 2. Allowed: the autopsy is not performed. -/
def directorWaiver : Norm Death Autopsy :=
  { source := src "čl. 122 st. 1"
    scope := fun d => d.inInstitution = true ∧ d.familyAskedWaiver = true
    exceptions := [mandatoryList]
    deontic := .permission fun _ a => a = .notPerformed }

/-- Čl. 121 st. 2 alineja 4: "Obdukcija se provodi: … kada građani umru u zdravstvenoj ustanovi." -/
def autopsyInInstitution : Norm Death Autopsy :=
  { source := src "čl. 121 st. 2 alineja 4"
    scope := fun d => d.inInstitution = true
    deontic := .duty fun _ a => a = .performed }

/-- Witness: a patient treated for several days in the Županijska bolnica Livno dies of a suspected infectious disease,
not suddenly and not during an intervention; the treating doctor makes no demand; the spouse asks for no autopsy. -/
def witness : Death :=
  { medical := { suspectedInfection := true }, inInstitution := true, familyAskedWaiver := true,
    unnaturalOrSudden := false, duringIntervention := false, treatingDoctorDemands := false }

/-- The same illness, the death at home: the duty governs, the waiver does not. -/
def diedAtHome : Death := { witness with inInstitution := false }

/-- An expected hospital death of a known, non-infectious illness: the waiver governs. -/
def ordinaryDeath : Death := { witness with medical := { suspectedInfection := false } }

theorem waiver_applies : directorWaiver.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [directorWaiver, List.mem_singleton] at he
  subst he
  simp [mandatoryList, witness]

theorem collide (h : Determined [publicHealthReasons] witness.medical) :
    Collide directorWaiver autopsyForPublicHealth witness :=
  ⟨waiver_applies, Norm.applies_of_no_exceptions rfl (h _ (List.mem_singleton.mpr rfl)),
    ⟨.notPerformed, rfl, fun h => Autopsy.noConfusion h⟩⟩

/-- The witness in words: a patient treated for several days in the hospital in Livno dies there of a suspected infectious
disease, and the epidemiological service needs an autopsy to confirm it. The death was neither unnatural nor sudden, nor
during an intervention, and the treating doctor makes no express demand; the spouse asks that no autopsy be done. Čl. 121
st. 2 alineja 2 has the autopsy performed; čl. 122 st. 1 lets the director decide that it is not, and no case of st. 2
stands in the way. The scopes cross, and nothing in the act orders the two. The conflict holds if the competent body
determines the medical need in the witness (`h`) and not for an ordinary hospital death (`hOrd`). -/
theorem conflict (h : Determined [publicHealthReasons] witness.medical)
    (hOrd : ¬ publicHealthReasons.Holds ordinaryDeath.medical) :
    GenuineConflict directorWaiver autopsyForPublicHealth :=
  ⟨witness, collide h, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ordinaryDeath) ⟨rfl, rfl⟩ hOrd)
    (not_moreSpecific_of (t := diedAtHome) (h _ (List.mem_singleton.mpr rfl)) (fun ⟨hi, _⟩ => Bool.noConfusion hi))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: in a case of čl. 122 st. 2 the waiver does not govern and nothing collides. -/
theorem no_collision_mandatory (d : Death) (h : mandatoryList.holds d) :
    ¬ Collide directorWaiver autopsyForPublicHealth d :=
  not_collide_of_defeated_left ⟨mandatoryList, List.mem_singleton.mpr rfl, h⟩

/-- Control: against alineja 4 (every death in an institution) the waiver is strictly narrower, so *lex specialis* settles
that pair. The claim is about alineja 2 only. -/
theorem waiver_settles_alineja4 : Settled directorWaiver autopsyInInstitution :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { witness with familyAskedWaiver := false }, rfl, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0879
