import BihLaw.Patterns.Numeric

/-!
# BIH-3191 (rejected): disciplinary decision that gives a judge or prosecutor a written warning that is not made public: published on the Council's website (Poslovnik VSTV čl. 113e st. 1, 3) vs not made public (Zakon o VSTV čl. 58 st. 1 tač. a)

Formalized in MH-2198.

* Poslovnik čl. 113e st. 1: 'na internet stranici Vijeća objavljuju se odluke Prvostepene disciplinske komisije, odluke Drugostepene disciplinske komisije i odluke Vijeća kao cjeline'. St. 3: 'Odluke se objavljuju u cijelosti, uz
  ispuštanje ličnih podataka o strankama, njihovim zastupnicima, punomoćnicima i svjedocima, te ispuštanje onih informacija u odnosu na koje je u toku disciplinskog postupka bila isključena javnost.'
* Zakon čl. 58 st. 1 tač. a: 'pismenu opomenu koja se javno ne objavljuje'; tač. b: 'javnu opomenu'.

**What is not made public: that this judge was warned.** Čl. 58 st. 1 lists measures against a judge or prosecutor and sets the warning of tač. a against the public one of tač. b. What makes a warning public is shown by čl. 113 st. 2 of the
rules: the operative part is read out at the general session of the judge's own court, where everyone knows whom it concerns. The law also wants decisions open to the public (čl. 68 tač. d: 'pravo da odluke budu javno objavljene i/ili na neki
način dostupne javnosti') and makes no exception for a warning. A decision published without the personal data of the parties keeps both: the public learns how such cases are decided, not who was warned.

**Recognised from the facts?** 'Lični podaci' are all data on a person 'čiji je identitet utvrđen ili se može utvrditi' (Zakon o zaštiti ličnih podataka, Službeni glasnik BiH 12/25, čl. 4 tač. a). So whatever gives the judge away is left out too.
Where that is not done, čl. 113e is broken as well.

This is an inference from the words of the two acts; no clause says it. The reading not taken, where tač. a forbids publishing the decision in any form, collides, and no rule would settle it (`conflict_if_any_form`).
-/

namespace BihLaw.Findings.Bih3191

open BihLaw BihLaw.Patterns

def rules (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, 26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26",
    article }

def lawOnCouncil (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

/-- A disciplinary decision. -/
structure Decision where
  /-- a final decision was made in the case (čl. 113e st. 2) -/
  final : Bool
  /-- it gives the written warning of čl. 58 st. 1 tač. a -/
  privateWarning : Bool
  deriving DecidableEq, Repr

/-- What the Council puts on its website. -/
inductive Website where
  | nothing
  /-- the decision without the data from which a party can be identified -/
  | withoutPersonalData
  | withPersonalData
  deriving DecidableEq, Repr

/-- Čl. 113e st. 1, 2, 3 (quoted above). Condition: the decision is final; no measure is excepted. Compliant: it is published, without personal data. -/
def published : Norm Decision Website :=
  { source := rules "čl. 113e st. 1, 3"
    scope := fun d => d.final = true
    deontic := .duty fun _ w => w = .withoutPersonalData }

/-- Čl. 58 st. 1 tač. a (quoted above). Condition: the measure is the written warning. Compliant: the public is not told who was warned. -/
def warningNotPublic : Norm Decision Website :=
  { source := lawOnCouncil "čl. 58 st. 1 tač. a"
    scope := fun d => d.privateWarning = true
    deontic := .duty fun _ w => w ≠ .withPersonalData }

/-- Publication without personal data honours both. -/
theorem not_genuine : ¬ GenuineConflict published warningNotPublic :=
  not_genuine_of_no_collide fun _ h => h.2.2 .withoutPersonalData ⟨rfl, fun h => nomatch h⟩

/-- The law's rule on the reading not taken: the decision may not be published in any form. -/
def decisionNotPublished : Norm Decision Website :=
  { warningNotPublic with deontic := .duty fun _ w => w = .nothing }

/-- Control: on that reading a final decision with a written warning must be published and must not be. -/
theorem conflict_if_any_form : GenuineConflict published decisionNotPublished :=
  ⟨⟨true, true⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h1, h2⟩ => Website.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3191
