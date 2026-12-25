import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1894, cross-check (MH-1728)

Second formalization, written without reading `BihLaw.Findings.Bih1894` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

**The law.** Zakon o azilu čl. 75: "Na lični zahtjev, odnosno zahtjev staratelja, opunomoćenika ili zakonskog
zastupnika stranca kome je konačnom odlukom iz člana 41. (1) a) ovog zakona priznat status izbjeglice u BiH
Ministarstvo može izdati putnu ispravu". An authorised person may file. 'Može' concerns the issue of the document,
not who may file.

**The rulebook.** Čl. 5 st. 1: "Zahtjev za izdavanje putne isprave, lice s priznatim izbjegličkim statusom … podnosi
lično Ministarstvu sigurnosti". St. 2 (mobile station for the seriously ill and immobile) and st. 3 (a parent or
guardian for minors and persons without legal capacity) are its exceptions; neither knows an authorised person.
Čl. 6 st. 2 (photograph, fingerprint, signature) needs the refugee's presence for those data; it says nothing on who
files. Čl. 10 lets an authorised person collect the document.

**The third norm.** Zakon o putnim ispravama čl. 18 st. 1 also says "podnosi se lično", for every travel document. It
is a law, so it could support the rulebook. But čl. 75 is narrower (refugees only) and later, so it prevails
(`asylum_settled_over_travel`).


**Dates.** Zakon o azilu: 11/16 of 19. 2. 2016, in force on the eighth day (čl. 83), 27. 2. 2016. Rulebook 65/16 of
2. 9. 2016, in force 10. 9. 2016 (čl. 17). Zakon o putnim ispravama: 4/97 of 23. 12. 1997, in force 31. 12. 1997
(čl. 35), last amended by 60/13. The dates decide nothing between a law and a bylaw.
-/

namespace BihLaw.Findings.Bih1894CrossCheck

open BihLaw

/-- Who hands the application in. -/
inductive Filer where
  | podnosilacLicno
  | roditelj
  | staratelj
  | zakonskiZastupnik
  | opunomocenik
  deriving Repr, DecidableEq

/-- An application for a travel document of BiH. -/
structure Situation where
  /-- a foreigner recognised as a refugee by a final decision of čl. 41 (1) a), the status lasting -/
  refugee : Bool
  /-- 'maloljetno lice' or 'poslovno nesposobno lice' -/
  minorOrIncapable : Bool
  /-- 'teško bolesna i nepokretna lica' -/
  gravelyIllAndImmobile : Bool
  /-- a diplomatic or official passport, or a putni list issued ex officio (law čl. 18 st. 1, 'osim') -/
  diplomaticOfficialOrPutniList : Bool
  deriving Repr, DecidableEq

def asylumSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o azilu",
    gazette := "Službeni glasnik BiH 11/16, 16/16", article := article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o putnoj ispravi za izbjeglice",
    gazette := "Službeni glasnik BiH 65/16", article := article }

def travelSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
    article := article }

/-- Zakon o azilu čl. 75: for a refugee with a final recognition, the application may be the refugee's own or that of a
guardian, an authorised person or a legal representative. -/
def asylum : Norm Situation Filer :=
  { source := asylumSource "čl. 75", enacted := 20160227,
    scope := fun s => s.refugee = true ∧ s.diplomaticOfficialOrPutniList = false,
    deontic := .permission fun _ f =>
      f = .podnosilacLicno ∨ f = .staratelj ∨ f = .opunomocenik ∨ f = .zakonskiZastupnik }

/-- Rulebook čl. 5 st. 1: a person with refugee status files in person; st. 2 and st. 3 are exceptions. -/
def rulebook : Norm Situation Filer :=
  { source := rulebookSource "čl. 5 st. 1", enacted := 20160910,
    scope := fun s => s.refugee = true ∧ s.diplomaticOfficialOrPutniList = false,
    exceptions :=
      [ { source := rulebookSource "čl. 5 st. 2", holds := fun s => s.gravelyIllAndImmobile = true },
        { source := rulebookSource "čl. 5 st. 3", holds := fun s => s.minorOrIncapable = true } ],
    deontic := .duty fun _ f => f = .podnosilacLicno }

/-- Zakon o putnim ispravama čl. 18 st. 1: "Zahtjev za izdavanje putne isprave podnosi se lično, osim zahtjeva za
izdavanje diplomatskog i službenog pasoša … kao i putnog lista"; st. 2 for minors and persons without capacity. -/
def travel : Norm Situation Filer :=
  { source := travelSource "čl. 18 st. 1", enacted := 19971231,
    scope := fun s => s.diplomaticOfficialOrPutniList = false,
    exceptions := [ { source := travelSource "čl. 18 st. 2", holds := fun s => s.minorOrIncapable = true } ],
    deontic := .duty fun _ f => f = .podnosilacLicno }

theorem unsettled : ¬ Settled asylum rulebook ∧ ¬ Settled rulebook asylum :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- A healthy adult refugee with legal capacity. -/
def witness : Situation := ⟨true, false, false, false⟩

/-- A healthy adult refugee sends an authorised person to file the application. Čl. 75 of the law allows it; čl. 5 st. 1
of the rulebook requires the refugee to file in person, and neither of its exceptions covers the case. -/
theorem conflict : GenuineConflict asylum rulebook := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨rfl, rfl⟩, ?_⟩, .opunomocenik, ?_, ?_⟩, unsettled⟩
  · intro e he
    simp only [rulebook, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [witness]
  · exact Or.inr (Or.inr (Or.inl rfl))
  · intro h; cases h

/-- The general rule of čl. 18 st. 1 does not rescue the rulebook: čl. 75 is of the same order and rank, narrower and
later, and no rule points back. -/
theorem asylum_settled_over_travel : Settled asylum travel := by
  refine ⟨⟨.specialis, rfl, rfl, rfl, fun t h => h.2, ⟨false, false, false, false⟩, rfl, fun h => nomatch h.1⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact nomatch (hp.2.2.1 ⟨false, false, false, false⟩ rfl).1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.2.1 (by decide)
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih1894CrossCheck
