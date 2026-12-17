import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0167: an autopsy is performed when epidemiological reasons require it (FBiH Zakon o zdravstvenoj zaštiti čl. 208 st. 2 tač. 2) vs the director may waive the autopsy at the family's request, with that ground missing from the mandatory list (čl. 209 st. 1 and 2)

Zakon o zdravstvenoj zaštiti (FBiH; Službene novine Federacije BiH 46/10, 75/13; not an official consolidated text,
46/10 with 75/13 applied, which replaces only čl. 53; čl. 207–210 as in corpus/). Formalized in MH-448.

čl. 208: 'Radi utvrđivanja uzroka smrti provodi se obdukcija tijela umrlog lica. Obdukcija se provodi: 1) kada
postoji sumnja ili je očigledno da je smrt prouzrokovana krivičnim djelom …; 2) kada je to potrebno radi zaštite
zdravlja ljudi, odnosno kada to zahtijevaju epidemiološki, sanitarni i drugi stručni medicinski razlozi; 3) kada
zahtjev za obdukciju postavi uža porodica umrlog lica, …'. St. 3 charges the cost of the autopsy of tač. 2 to the
payer of the deceased's treatment; st. 4: 'U ostalim slučajevima obdukcija se provodi na zahtjev i trošak
odgovarajućih organa, privrednih društava i drugih pravnih lica, odnosno porodice umrlog lica, kada je smrt
nastupila izvan zdravstvene ustanove.'

čl. 209 st. 1: 'Ako je lice umrlo u zdravstvenoj ustanovi direktor na zahtjev člana uže porodice umrlog lica, i to:
bračni ili vanbračni drug, punoljetno dijete, roditelj, punoljetni brat ili sestra umrlog lica, odnosno staratelja
umrlog lica može odlučiti da se obdukcija ne provodi.' St. 2: 'Izuzetno od stava 1. ovoga člana, obdukcija se mora
provesti: 1) ako se radi o neprirodnoj smrti ili smrti nepoznatog uzroka; 2) ako smrt nastupi tokom dijagnostičkog
ili terapijskog zahvata; 3) ako smrt nastupi u roku od 24 časa od prijema lica u zdravstvenu ustanovu; 4) ako je
lice učestvovalo u kliničkom ispitivanju …; 5) ako je lice umrlo u zavodu za izvršenje krivičnih sankcija …'.
The epidemiological ground of čl. 208 st. 2 tač. 2 is not in that list.

Modelling choices.
* Situation: a death: whether in a health institution, whether a close family member (or the guardian) asked that
  no autopsy be performed, the five grounds of čl. 209 st. 2, and whether the cause was an infectious disease (a
  fact for the determination below; no norm tests it). Whether public health or epidemiological, sanitary
  or other medical reasons require an autopsy is an `OpenTerm` (`publicHealthReasons`): a medical determination the
  law gives no criteria for.
* Conduct: whether the autopsy is performed.
* čl. 208 st. 2 tač. 2 is a duty ('provodi se', with its cost in st. 3). čl. 209 st. 1 is a permission given to the
  director ('može odlučiti da se obdukcija ne provodi'), with st. 2 as its `Exception` ('Izuzetno od stava 1.').
* The waiver's scope is written as čl. 209 st. 1 writes it: a death in an institution and a family request. It is not
  confined to deaths where čl. 208 st. 2 tač. 2 calls for an autopsy: an autopsy of an institutional death may be
  called for on other grounds too (čl. 208 st. 1, st. 2 tač. 3 at another relative's request, st. 4 at the request of
  organs, companies and other legal persons, the place condition there attaching to the family). So the two scopes
  cross, and specialis settles nothing (`unsettled_within_act_of_incomparable`). Refuting each direction of
  `MoreSpecific` needs a determination of the open term in a second situation; the theorem takes them as hypotheses.
* One act, so posterior does not apply; neither article names the other, so no express rule.
-/

namespace BihLaw.Findings.Bih0167

/-- A death and the requests made about the autopsy. -/
structure Death where
  /-- The person died in a health institution (čl. 209 st. 1). -/
  inInstitution : Bool
  /-- A close family member named in čl. 209 st. 1, or the guardian, asked that no autopsy be performed. -/
  familyAskedWaiver : Bool
  /-- čl. 209 st. 2 tač. 1: 'neprirodnoj smrti ili smrti nepoznatog uzroka'. -/
  unnaturalOrUnknown : Bool
  /-- čl. 209 st. 2 tač. 2: 'tokom dijagnostičkog ili terapijskog zahvata'. -/
  duringIntervention : Bool
  /-- čl. 209 st. 2 tač. 3: 'u roku od 24 časa od prijema lica u zdravstvenu ustanovu'. -/
  within24h : Bool
  /-- čl. 209 st. 2 tač. 4: the person took part in a clinical trial or other scientific study in the institution. -/
  clinicalTrial : Bool
  /-- čl. 209 st. 2 tač. 5: died in a prison, detention unit or other institution of forced placement. -/
  forcedPlacement : Bool
  /-- The person died of an infectious disease. A fact the determination of `publicHealthReasons` weighs; no norm
  tests it directly. It tells the witness from `ordinaryInstitutionalDeath`. -/
  infectiousDisease : Bool
  deriving Repr

/-- Whether the autopsy is performed. -/
inductive Autopsy where
  | performed
  | notPerformed
  deriving Repr, DecidableEq

def zzzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- čl. 208 st. 2 tač. 2: 'kada je to potrebno radi zaštite zdravlja ljudi, odnosno kada to zahtijevaju
epidemiološki, sanitarni i drugi stručni medicinski razlozi'. -/
def publicHealthReasons : OpenTerm Death :=
  { term := "kada je to potrebno radi zaštite zdravlja ljudi, odnosno kada to zahtijevaju epidemiološki, sanitarni i drugi stručni medicinski razlozi"
    source := zzzSource "čl. 208 st. 2 tač. 2"
    decidedBy := "the doctor establishing the cause of death and the competent epidemiological service (čl. 210: the Federal Minister's rulebook on examining the dead), under the sanitary inspection's and the courts' review"
    why := "a professional medical judgment; the law gives no criteria for when public health or epidemiological, sanitary or other medical reasons require an autopsy" }

/-- čl. 209 st. 2: 'Izuzetno od stava 1. ovoga člana, obdukcija se mora provesti: 1) … 5) …'. -/
def mandatoryList : Exception Death :=
  { source := zzzSource "čl. 209 st. 2"
    holds := fun d => d.unnaturalOrUnknown = true ∨ d.duringIntervention = true ∨ d.within24h = true ∨
      d.clinicalTrial = true ∨ d.forcedPlacement = true }

/-- čl. 208 st. 2 tač. 2: "Obdukcija se provodi: … 2) kada je to potrebno radi zaštite zdravlja ljudi, odnosno kada
to zahtijevaju epidemiološki, sanitarni i drugi stručni medicinski razlozi;".

Conditions encoded: the open term holds. Compliant: the autopsy is performed. -/
def autopsyForPublicHealth : Norm Death Autopsy :=
  { source := zzzSource "čl. 208 st. 2 tač. 2"
    scope := fun d => publicHealthReasons.Holds d
    deontic := .duty fun _ a => a = .performed }

/-- čl. 209 st. 1: "Ako je lice umrlo u zdravstvenoj ustanovi direktor na zahtjev člana uže porodice umrlog lica, i
to: bračni ili vanbračni drug, punoljetno dijete, roditelj, punoljetni brat ili sestra umrlog lica, odnosno staratelja
umrlog lica može odlučiti da se obdukcija ne provodi."

Conditions encoded: a death in a health institution and a request of a close family member or the guardian.
Exception: the mandatory list of st. 2. Allows: the autopsy is not performed. -/
def directorWaiver : Norm Death Autopsy :=
  { source := zzzSource "čl. 209 st. 1"
    scope := fun d => d.inInstitution = true ∧ d.familyAskedWaiver = true
    exceptions := [mandatoryList]
    deontic := .permission fun _ a => a = .notPerformed }

/-- Witness: a patient dies in hospital of a known infectious disease, three days after admission, not during an
intervention, not in a clinical trial and not in custody; the spouse asks that no autopsy be performed. -/
def witness : Death :=
  { inInstitution := true, familyAskedWaiver := true, unnaturalOrUnknown := false, duringIntervention := false,
    within24h := false, clinicalTrial := false, forcedPlacement := false, infectiousDisease := true }

/-- A person who dies at home of the same infectious disease: the waiver does not reach that death. -/
def diedAtHome : Death :=
  { witness with inInstitution := false }

/-- A patient who dies in hospital of a known, non-infectious cause after a long illness, the spouse asking for no
autopsy, where no public-health reason calls for one (an autopsy asked for on another ground, čl. 208 st. 4). -/
def ordinaryInstitutionalDeath : Death :=
  { witness with infectiousDisease := false }

theorem collide (h : Determined [publicHealthReasons] witness) :
    Collide directorWaiver autopsyForPublicHealth witness := by
  refine ⟨⟨⟨rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl (h _ (List.mem_singleton.mpr rfl)), ?_⟩
  · intro e he
    simp only [directorWaiver, List.mem_singleton] at he
    subst he
    simp [mandatoryList, witness]
  · exact ⟨.notPerformed, rfl, fun h => Autopsy.noConfusion h⟩

/-- The witness in words: a patient dies in hospital of a known infectious disease, more than 24 hours after
admission, not during an intervention, not in a clinical trial and not in custody, and the epidemiologist finds an
autopsy necessary to protect public health; the spouse asks that none be performed. čl. 208 st. 2 tač. 2 requires
the autopsy. čl. 209 st. 1 lets the director decide that it is not performed, and none of the cases of st. 2 that
take a death out of the waiver holds. The scopes cross: the waiver reaches institutional deaths with no public-health
reason (`hOrd`), the duty reaches deaths outside institutions (`hHome`). One act, so posterior does not apply; no
clause orders them: the collision is genuine, if the competent body determines the public-health reason so. -/
theorem conflict (h : Determined [publicHealthReasons] witness)
    (hHome : publicHealthReasons.Holds diedAtHome)
    (hOrd : ¬ publicHealthReasons.Holds ordinaryInstitutionalDeath) :
    GenuineConflict directorWaiver autopsyForPublicHealth := by
  refine ⟨witness, collide h, unsettled_within_act_of_incomparable rfl ?_ ?_
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact fun hm => hOrd (hm.1 ordinaryInstitutionalDeath ⟨rfl, rfl⟩)
  · exact not_moreSpecific_of (t := diedAtHome) hHome (fun ⟨hi, _⟩ => Bool.noConfusion hi)

/-- Where a case of the mandatory list holds (here: death within 24 hours of admission), nothing collides: the
waiver does not govern. -/
theorem no_collision_mandatory (d : Death) (h : d.within24h = true) :
    ¬ Collide directorWaiver autopsyForPublicHealth d :=
  not_collide_of_defeated_left ⟨mandatoryList, List.mem_singleton.mpr rfl, Or.inr (Or.inr (Or.inl h))⟩

end BihLaw.Findings.Bih0167
