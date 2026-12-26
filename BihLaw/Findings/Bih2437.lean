import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-2437: who sets the terms of paying the fee for the use of building land in an area important for Srednjobosanski kanton, before the judgment U-64/17: the Government of the Canton (Zakon o prostornom uređenju čl. 92 st. 6) vs the municipal council in the decision that introduces the fee (FBiH Zakon o građevinskom zemljištu, 67/05, čl. 73 st. 3)

Formalized in MH-1835.

Zakon o prostornom uređenju (Službene novine Srednjobosanskog kantona 11/14, 1/25):
* čl. 92 st. 6: 'Način i uvjete plaćanja troškova uređenja i opremanja građevinskog zemljišta, naknade za upotrebu građevinskog zemljišta i naknade
  za pogodnost korištenja građevinskog zemljišta utvrđuje općinsko vijeće, a za područja značajna za Kanton – Vlada Kantona svojim propisom.'
* čl. 92 st. 1: 'Uređenje građevinskog zemljišta finansira se … iz naknade za korištenje građevinskog zemljišta (rente) i naknade za pogodnost
  građevinskog zemljišta, u skladu s važećim Zakonom o građevinskom zemljištu Federacije Bosne i Hercegovine, te iz drugih sredstava.'
* čl. 24 st. 1: 'Prostorni plan područja s posebnim obilježjima donosi se za područje važno za Kanton ako se ta obaveza utvrdi prostornim planom
  Kantona.' St. 2 names, among others, 'historijskih i ambijentalnih cjelina', 'rekreacijskih područja i banja'.

FBiH Zakon o građevinskom zemljištu as in 67/05 (ZGZ; the excerpt kept for facts before the judgment U-64/17):
* čl. 73 st. 1: 'Odlukom općinskog vijeća kojom se uvodi obaveza plaćanja naknade za korišćenje gradskog građevinskog zemljišta (renta) određuju se
  osnovi i mjerila …'
* čl. 73 st. 3: 'Odlukom iz stava 1. ovog člana određuju se i način i rokovi plaćanja naknade za korišćenje gradskog građevinskog zemljišta.'

**One body.** The cantonal sentence shares one matter out between two bodies: the council sets it, 'a za' areas important for the Canton the
Government. There the Government acts in the council's place, so terms set by the council, also within a framework of the Government, are not
what the sentence orders (`Share.instead`). The federal law has the council's own decision contain the manner and time limits. If the Government
could act beside the council (`Share.beside`), both could set terms and nothing collides (`no_collision_if_beside`); that is how BIH-2436
(Hercegovačko-neretvanski kanton) was rejected, whose law does not share the matter out. Terms that the council only copies from the Government's
regulation are set by the Government.

**The matter is the same.** 'Način' stands in both. The federal 'rokovi' are among the cantonal 'uvjeti': st. 6 leaves no other place for the time of
payment.

**Areas important for the Canton.** The law does not define them. The scope takes only those the canton's spatial plan has marked as such by
ordering a plan of an area with special features (čl. 24 st. 1), which is a fact and not an assessment; čl. 17 tač. d calls these areas 'od značaja za
Kanton'. Such an area can hold town building land: čl. 24 st. 2 names spas and historic ensembles, and a council may determine land for
recreation and tourist centres as town building land (ZGZ čl. 12 st. 1 item 3). Outside these areas the council decides under both laws
(`no_collision_elsewhere`).

**The reference in čl. 92 st. 1** (`Reference`) speaks of the financing. St. 6 gives the terms of payment its own rule for these areas and does not repeat
the reference. If it kept the federal rule on the terms in place, nothing would collide (`no_collision_if_reference_keeps_federal_rule`).

**Time.** Only facts from the publication of 67/05 (30. 11. 2005; its čl. 97 names an earlier day, not used here) to the day before the judgment
was published (94/18, 23. 11. 2018) are in the scope of the federal norm. A law found unconstitutional is not applied 'од дана објављивања
пресуде' (Zakon o postupku pred Ustavnim sudom FBiH, 6/95, 37/03, čl. 40 st. 1), so until then these provisions applied; whether the Court
kept them longer (čl. 40 st. 3, at most six months) is not known and not needed.
The day of issue 11/14 is not known (September 2014); by 8. 10. 2014 the cantonal law was in force (čl. 120: the eighth day after publication).

**Priority.** Two legal orders; the federal law is the higher one, which names the norm to apply without settling the pair (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih2437

open BihLaw

/-- The fee for the use of building land in a municipality of the canton. -/
structure Case where
  date : Date
  /-- the land is 'gradsko građevinsko zemljište' -/
  townLand : Bool
  /-- the council adopts the decision that introduces the fee -/
  introduced : Bool
  /-- the land lies in an area for which the canton's spatial plan orders a plan of an area with special features (čl. 24 st. 1) -/
  importantForCanton : Bool
  deriving Repr

/-- Who sets the manner, conditions and time limits of payment. -/
inductive Setting where
  | byCouncil
  | byGovernment
  /-- the Government sets a framework, the council the terms within it -/
  | councilWithinGovernmentFramework
  deriving Repr, DecidableEq

/-- How čl. 92 st. 6 shares the matter out. -/
inductive Share where
  | instead
  | beside
  deriving Repr, DecidableEq

/-- What the reference to the federal law in čl. 92 st. 1 covers. -/
inductive Reference where
  | financingOnly
  | wholeRegime
  deriving Repr, DecidableEq

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Službene novine Srednjobosanskog kantona 11/14, 1/25", article }

def fedSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine (67/05)",
    gazette := "Službene novine Federacije BiH 67/05", article }

/-- Čl. 92 st. 6, second half (quoted above). Conditions encoded: the fee for the use of building land; an area important for the Canton; the law is in
force. Exception: čl. 92 st. 1, by its reading. Compliant: the Government sets the terms; on the other reading it takes part in setting them. -/
def governmentSets (h : Share) (r : Reference) : Norm Case Setting :=
  { source := cantonSrc "čl. 92 st. 6"
    scope := fun s => s.introduced = true ∧ s.importantForCanton = true ∧ s.date ≥ ⟨2014, 10, 8⟩
    exceptions := [{ source := cantonSrc "čl. 92 st. 1", holds := fun s => s.townLand = true ∧ r = .wholeRegime }]
    deontic := .duty fun _ x => x = .byGovernment ∨ (h = .beside ∧ x = .councilWithinGovernmentFramework) }

/-- ZGZ čl. 73 st. 3 with st. 1 (quoted above). Conditions encoded: town building land; the council introduces the fee; the time described in the
header. Compliant: the council's decision sets the terms, alone or within a framework. -/
def councilSets : Norm Case Setting :=
  { source := fedSrc "čl. 73 st. 3"
    scope := fun s => s.townLand = true ∧ s.introduced = true ∧ s.date ≥ ⟨2005, 11, 30⟩ ∧ s.date < ⟨2018, 11, 23⟩
    deontic := .duty fun _ x => x = .byCouncil ∨ x = .councilWithinGovernmentFramework }

/-- May 2016: a council introduces the fee for town building land in a spa area for which the canton's plan orders a plan of its own. -/
def witness : Case := { date := ⟨2016, 5, 2⟩, townLand := true, introduced := true, importantForCanton := true }

theorem canton_applies : (governmentSets .instead .financingOnly).applies witness := by
  refine ⟨⟨rfl, rfl, by decide⟩, ?_⟩
  intro e he h
  rw [List.mem_singleton.1 he] at h
  exact Reference.noConfusion h.2

/-- The witness in words: in May 2016 a municipal council introduces the fee for the use of town building land in a spa area that the canton's spatial
plan marks as important for the Canton. The cantonal law has the Government set how and when the fee is paid, in the council's place; the
federal law has the council's decision set it. -/
theorem conflict : GenuineConflict (governmentSets .instead .financingOnly) councilSets := by
  refine ⟨witness, ⟨canton_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro x ⟨h1, h2⟩
  rcases h1 with h1 | ⟨h1, _⟩
  · subst h1
    rcases h2 with h2 | h2 <;> cases h2
  · cases h1

/-- Control, the reading not taken: a Government that acts beside the council leaves it room to set the terms. -/
theorem no_collision_if_beside (r : Reference) (s : Case) : ¬ Collide (governmentSets .beside r) councilSets s :=
  fun ⟨_, _, h⟩ => h .councilWithinGovernmentFramework ⟨Or.inr ⟨rfl, rfl⟩, Or.inr rfl⟩

/-- Control, the reading not taken: the reference to the federal law keeps its rule on the terms of payment. -/
theorem no_collision_if_reference_keeps_federal_rule (h : Share) (s : Case) : ¬ Collide (governmentSets h .wholeRegime) councilSets s :=
  fun ⟨⟨_, hx⟩, ⟨hf, _⟩, _⟩ => hx _ (List.Mem.head _) ⟨hf.1, rfl⟩

/-- Control: outside the areas important for the Canton the Government has nothing to set. -/
theorem no_collision_elsewhere (h : Share) (r : Reference) (s : Case) (hs : s.importantForCanton = false) :
    ¬ Collide (governmentSets h r) councilSets s :=
  fun ⟨⟨hc, _⟩, _, _⟩ => Bool.noConfusion (hs.symm.trans hc.2.1)

end BihLaw.Findings.Bih2437
