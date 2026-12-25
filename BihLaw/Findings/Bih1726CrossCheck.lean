import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1726, cross-check (MH-1532)

Second formalization, written without reading `BihLaw.Findings.Bih1726` or the finding's explanation
(docs/method/cross-check.md). Written from the claim and the text in
`corpus/state/zakon-o-putnim-ispravama-bosne-i-hercegovine/`.

**The law.** Zakon o putnim ispravama Bosne i Hercegovine, čl. 12 (the 'putni list'):

* st. 1: "Putni list izdaje se licu koje boravi u inostranstvu bez pasoša, radi povratka u Bosnu i Hercegovinu."
* st. 2: "Oblik i sadržaj putnog lista propisat će Ministarstvo civilnih poslova BiH"
* st. 4: "Oblik i sadržaj putnog lista će propisati Ministarstvo inostranih poslova Bosne i Hercegovine."
* čl. 4 st. 1 lists the 'putni list' among the documents of BiH citizens, st. 3 the separate 'putni list za
  strance', which the Ministry of Security issues (čl. 13 st. 4). Čl. 12 is about the first.
* čl. 16 st. 2 gives the form of the *application* for a putni list to the foreign ministry: another form, so it
  does not divide the subject of st. 2 and st. 4.

**The collision.** The form and content of the putni list are to be prescribed by the Ministry of Civil Affairs
(st. 2) and by the Ministry of Foreign Affairs (st. 4). čl. 13 st. 1 names them as two bodies (items 2 and 3).

**Priority.** One act, the same subject in the same words, no clause ordering them.

**Reading.** "propisat će" is a rule of competence: the form is lawfully prescribed by that ministry. The law does
not provide for a joint act or for one ministry's consent to the other's. The Ministry of Civil Affairs' rulebook on
the putni list was issued under čl. 12; that one of two bodies acted does not remove the other paragraph.
-/

namespace BihLaw.Findings.Bih1726CrossCheck

open BihLaw

/-- The body that prescribes a form. -/
inductive Body where
  /-- Ministarstvo civilnih poslova BiH -/
  | civilAffairs
  /-- Ministarstvo inostranih (vanjskih) poslova BiH -/
  | foreignAffairs
  | other
  deriving Repr, DecidableEq

/-- What is being prescribed. -/
inductive Subject where
  /-- the form and content of the putni list of čl. 12 -/
  | putniList
  /-- the application form for it (čl. 16 st. 2) -/
  | putniListApplication
  /-- the putni list for foreigners (čl. 4 st. 3) -/
  | putniListForForeigners
  | other
  deriving Repr, DecidableEq

structure Situation where
  subject : Subject
  deriving Repr, DecidableEq

/-- The act that prescribes it. -/
structure Conduct where
  prescribedBy : Body
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
    article }

/-- čl. 12 st. 2: "Oblik i sadržaj putnog lista propisat će Ministarstvo civilnih poslova BiH". -/
def byCivilAffairs : Norm Situation Conduct :=
  { source := src "čl. 12 st. 2",
    scope := fun s => s.subject = .putniList,
    deontic := .duty fun _ c => c.prescribedBy = .civilAffairs }

/-- čl. 12 st. 4: "Oblik i sadržaj putnog lista će propisati Ministarstvo inostranih poslova Bosne i
Hercegovine." -/
def byForeignAffairs : Norm Situation Conduct :=
  { source := src "čl. 12 st. 4",
    scope := fun s => s.subject = .putniList,
    deontic := .duty fun _ c => c.prescribedBy = .foreignAffairs }

def witness : Situation := { subject := .putniList }

theorem collide : Collide byCivilAffairs byForeignAffairs witness := by
  refine ⟨⟨rfl, fun e he => by cases he⟩, ⟨rfl, fun e he => by cases he⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have h1' : c.prescribedBy = .civilAffairs := h1
  have h2' : c.prescribedBy = .foreignAffairs := h2
  rw [h1'] at h2'
  cases h2'

theorem unsettled :
    ¬ Settled byCivilAffairs byForeignAffairs ∧ ¬ Settled byForeignAffairs byCivilAffairs :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The form and content of the putni list a BiH citizen abroad without a passport gets for the return: čl. 12 st. 2
has the Ministry of Civil Affairs prescribe them, st. 4 the Ministry of Foreign Affairs. Both name exactly this
subject; one act is not of both ministries, and nothing orders the two paragraphs. -/
theorem conflict : GenuineConflict byCivilAffairs byForeignAffairs :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih1726CrossCheck
