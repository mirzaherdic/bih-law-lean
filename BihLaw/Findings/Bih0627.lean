import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0627: works of the annual plan started with the federal consent čl. 4 st. 2 now requires are still an offence "bez saglasnosti kantonalne uprave (član 4. stav 2.)"

Federacija BiH, Uredba o šumama (Službene novine Federacije BiH 83/09, 26/10, 33/10, 38/10, 60/11; 83/09 with 26/10,
38/10 and 60/11 applied in `corpus/`, no official consolidated text; 33/10 not found and not applied). Formalized in
MH-713.

čl. 4 st. 2 as replaced by 60/11 čl. 1: "Saglasnost, na godišnji plan gospodarenja šumama, koji je korisnik šuma dužan
dostaviti nakasnije do 30.11. tekuće za narednu godinu, daje Federalna uprava za šumarstvo u roku od 30 dana od dana
prijema plana za šumskoprivredna društva koja imaju važeću šumskoprivrednu osnovu. Za preduzeća koja nemaju važeću
šumskoprivrednu osnovu saglasnost daje Federalno ministarstvo poljoprivrede, vodoprivrede i šumarstva uz prethodno
pribavljenu saglasnost Federalne uprave za šumarstvo. Radovi predviđeni godišnjim planom gospodarenja ne mogu se
započeti bez saglasnosti Federalne uprave za šumarstvo odnosno Federalnog ministarstva poljoprivrede, vodoprivrede i
šumarstva."

čl. 4 st. 1: "Šumsko privredna osnova se realizuje godišnjim planovima koji sadrže prosječno jednu desetinu svih
planiranih radova po osnovi." čl. 3 st. 1: "Šumama na određenom području se gospodari po odredbama šumsko privredne
osnove, godišnjeg plana gospodarenja i projekta za izvođenje."

čl. 55 st. 1 tač. 1, original 83/09 text no amending decree changed: "Novčanom kaznom u iznosu od 5.000 do 10.000 KM
kaznit će se za prekršaj korisnik šume ili drugo pravno lice ako: 1. vrši radove bez saglasnosti kantonalne uprave
(član 4. stav 2.);". St. 2 fines the responsible person too.

**The permission.** Čl. 4 st. 2 is worded as a ban ('ne mogu se započeti bez'). It is read with čl. 3 st. 1 and čl. 4
st. 1, which make the forest be managed by the annual plan and the management plan be realised through it: the
consent of st. 2 is the act that clears the plan's works to start, and the Uredba names no other consent to them. So a
forest user whose annual plan has that consent, and whose works meet the other conditions of the Uredba for works of
their kind (an execution project, čl. 5; marking, project and notice before felling, čl. 6 st. 8; and the rest), may
start them. The other conditions are kept in the permission's scope (`otherConditionsMet`) so that it allows nothing
the rest of the Uredba forbids. On the stricter view that a ban grants no permission a contrario even so, there is no
permission and no conflict.

**The reading of tač. 1.** Its words name the body: works "bez saglasnosti kantonalne uprave". 60/11 moved the consent
to the Federal Forestry Administration and the Federal Ministry, and no provision of the Uredba gives the cantonal
administration a consent to works of the annual plan (čl. 44 st. 1 tač. f: it 'prati realizaciju šumsko privrednih
osnova putem godišnjih planova'; the consent of čl. 58 st. 4 is the cantonal ministry's, to the cantonal
administration's own felling plans for private forests). Read by its words, as a penal provision is read, tač. 1 fines
every forest user that does annual-plan works, the federal consent notwithstanding (`offence`). Read by its reference
alone ('works without the consent of čl. 4 st. 2', whoever gives it), it fines only works without the federal consent,
and the collision disappears (`no_collision_by_reference`). The finding rests on the first reading.

Modelling choices.
* Situation: a forest user (a cantonal forest company, čl. 3 st. 10) that does works foreseen by its annual management
  plan. Both norms speak of such works ('Radovi predviđeni godišnjim planom'; tač. 1's 'radove', read with its reference
  to čl. 4 st. 2), so that restriction is in the situation type, not in either norm.
* Conduct: whether the user does (starts) the works.
* Priority: one act, so posterior does not order them; the conditions cross (federal consent and the other conditions
  against no cantonal consent): `unsettled_within_act_of_incomparable`. Neither provision yields to or overrides the
  other.
* Time: čl. 4 st. 2 has this wording from 60/11 (the decree of 5. 9. 2011, gazette 60/11 of 14. 9. 2011, as the
  act's `meta.json` records them); čl. 55 is the 83/09 text. Both are provisions of the
  one version of the Uredba in `corpus/` and govern together from then until the Uredba ceased to apply, six months
  after judgment U-28/10 (34/11 of 6. 6. 2011). The witness is a case of that window; the norms are not dated, since
  within it they have the same dates.
-/

namespace BihLaw.Findings.Bih0627

open BihLaw

/-- A forest user that does works foreseen by its annual management plan. -/
structure Works where
  /-- The user has a valid forest management plan ('važeću šumskoprivrednu osnovu'). -/
  validOsnova : Bool
  /-- The Federal Forestry Administration consented to the annual plan. -/
  administrationConsent : Bool
  /-- The Federal Ministry consented to the annual plan (for a user without a valid management plan, after the
  Administration's prior consent). -/
  ministryConsent : Bool
  /-- The works meet the other conditions of the Uredba for works of their kind (execution project, marking, notice,
  and the rest). -/
  otherConditionsMet : Bool
  /-- The cantonal forestry administration consented to the works. -/
  cantonalConsent : Bool
  deriving Repr

/-- The consent čl. 4 st. 2 (60/11) requires: the Administration's for a user with a valid management plan, the
Ministry's for one without. -/
def Works.federalConsent (w : Works) : Prop :=
  (w.validOsnova = true ∧ w.administrationConsent = true) ∨
    (w.validOsnova = false ∧ w.ministryConsent = true)

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uredba o šumama",
    gazette := "Službene novine Federacije BiH 83/09, 26/10, 33/10, 38/10, 60/11",
    article }

/-- čl. 4 st. 2 (60/11), read with čl. 3 st. 1 and čl. 4 st. 1 (quoted above): works of the annual plan with the
consent of the Federal Forestry Administration, or of the Federal Ministry for a user without a valid management plan,
may be started.

Conditions encoded: works foreseen by the annual plan of a forest user (the situation type); the consent of the body
st. 2 names for that user; the other conditions of the Uredba for works of their kind met. No exception is written
elsewhere. Allowed: doing the works. -/
def annualPlanWorks : Norm Works Bool :=
  { source := src "čl. 4 st. 2",
    enacted := 20091231,
    scope := fun w => w.federalConsent ∧ w.otherConditionsMet = true,
    deontic := .permission fun _ c => c = true }

/-- čl. 55 st. 1 tač. 1 (quoted above), read by its words: a forest user or other legal person that does works
without the cantonal administration's consent commits an offence.

Conditions encoded: a forest user (the situation type) that does works ('vrši radove'; the conduct) without the
consent of the cantonal administration ('bez saglasnosti kantonalne uprave'). No exception is written elsewhere.
Compliant: not doing the works. -/
def offence : Norm Works Bool :=
  { source := src "čl. 55 st. 1 tač. 1",
    enacted := 20091231,
    scope := fun w => w.cantonalConsent = false,
    deontic := .duty fun _ c => c = false }

/-- Witness: in October 2011 a cantonal forest company with a valid forest management plan starts the felling,
thinning and road maintenance of its 2011 annual plan, to which the Federal Forestry Administration consented; the
execution projects are adopted, the trees marked and the cantonal administration and the municipality notified. The
cantonal administration gave no consent: no provision gives it one to give. -/
def witness : Works :=
  { validOsnova := true, administrationConsent := true, ministryConsent := false,
    otherConditionsMet := true, cantonalConsent := false }

/-- In the witness both norms govern: čl. 4 st. 2 allows the works, čl. 55 tač. 1 makes doing them an offence. -/
theorem collide : Collide annualPlanWorks offence witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨.inl ⟨rfl, rfl⟩, rfl⟩,
    Norm.applies_of_no_exceptions rfl rfl, ⟨true, rfl, Bool.noConfusion⟩⟩

/-- Works with federal consent and the other conditions met, and with the cantonal administration's consent too (a
case only the old čl. 4 st. 2 provided for): the permission governs and the offence does not. -/
def withBothConsents : Works := { witness with cantonalConsent := true }

/-- Works without any consent: the offence governs and the permission does not. -/
def withoutConsent : Works :=
  { validOsnova := true, administrationConsent := false, ministryConsent := false,
    otherConditionsMet := true, cantonalConsent := false }

/-- Works of the annual plan started with the federal consent čl. 4 st. 2 requires, by a user that meets every other
condition, are an offence under čl. 55 tač. 1 read by its words, because the cantonal administration gave no consent.
One act, conditions that cross, and no clause saying which prevails: the conflict is genuine. -/
theorem conflict : GenuineConflict annualPlanWorks offence :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := withBothConsents) ⟨.inl ⟨rfl, rfl⟩, rfl⟩ Bool.noConfusion)
      (not_moreSpecific_of (t := withoutConsent) (rfl : withoutConsent.cantonalConsent = false)
        (fun ⟨h, _⟩ => by
          rcases h with ⟨_, h⟩ | ⟨h, _⟩ <;> exact Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- čl. 55 st. 1 tač. 1 read by its reference alone: works without the consent of čl. 4 st. 2. -/
def offenceByReference : Norm Works Bool :=
  { offence with scope := fun w => ¬ w.federalConsent }

/-- Control: on that reading the two never collide. -/
theorem no_collision_by_reference (w : Works) : ¬ Collide annualPlanWorks offenceByReference w :=
  fun ⟨⟨⟨h, _⟩, _⟩, ⟨h', _⟩, _⟩ => h' h

end BihLaw.Findings.Bih0627
