import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1456: appeal against a decision of the Zapadnohercegovački kanton administrative inspection that applies a federal law: to the cantonal minister of justice and administration (Zakon o organizaciji tijela uprave čl. 128 st. 1) vs to the competent federal inspector (FBiH Zakon o organizaciji organa uprave čl. 144 st. 2 with čl. 126 st. 2 tač. 2)

Formalized in MH-1044. Cantonal law ("ZOTU"): Narodne novine Županije Zapadnohercegovačke 9/06, 6/20. Federal laws: Zakon o
organizaciji organa uprave ("ZOOU"), 35/05; Zakon o upravnom postupku ("ZUP"), 2/98, 48/99, 61/22.

The norms.
* ZOTU čl. 128 st. 1: 'Protiv rješenja Županijske upravne inspekcije donesenog na temelju stavka 1. članka 114. ovoga Zakona,
  rukovoditelj tijela uprave, odnosno upravne organizacije, kao i gradonačelnik i općinski načelnik i pravna osoba s javnim
  ovlastima, mogu … izjaviti žalbu ministru pravosuđa i uprave Županije.' Its inspection covers the 'pravilnosti primjene pravila
  postupka koja su uređena Zakonom o upravnom postupku' (čl. 126 st. 1 tač. 5), a federal law.
* ZOOU čl. 144 st. 2: 'U vršenju inspekcijskog nadzora iz stava 1. ovog člana kantonalna upravna inspekcija postupa u skladu sa
  odredbama čl. od 117. do 143. ovog Zakona.' čl. 126 st. 2 tač. 2: 'ako je rješenje donio kantonalni inspektor, a odnosi se na
  primjenu federalnog zakona žalba se izjavljuje nadležnom federalnom inspektoru, …'. čl. 144 st. 1 gives the cantonal
  administrative inspection matters regulated by federal law in municipal bodies (tač. 1) and in legal persons with public powers
  given by cantonal law (tač. 3), not in cantonal bodies (tač. 2).

**The readings the result rests on** (`Reading`). Each other choice removes the collision and is proved to.
1. `reservationEvery` (taken: false). ZOOU čl. 117 applies čl. 118 to 134, so also čl. 126, to 'inspekcije koje su organizirane u
   organima uprave, kao i na inspekcije organizirane u okviru posebnih uprava za inspekcije, ali samo u pitanjima koja zakonom o
   organiziranju tih inspekcija nisu drugačije uređena'. Taken: 'tih inspekcija' are those in special administrations, the ones
   'koje su posebnim zakonom organizirane' (čl. 18 st. 2); the administrative inspection sits in a ministry (ZOTU čl. 124
   st. 1). If the reservation covers every inspection and the ZOTU, which organises this one (čl. 124, 125), is such a law, čl. 126
   gives way to ZOTU čl. 128 (`no_collision_reservationEvery`). This is the main doubt; it is the same as in BIH-1453.
2. `article141Analogous` (taken: false). ZOOU čl. 141 st. 1 sends the appeal against 'rješenja federalnog upravnog inspektora' to
   the Federal Minister of Justice, and čl. 144 st. 2 applies it too; by analogy the cantonal inspector's cases would go to the
   cantonal minister. Not taken: čl. 141 only repeats for the federal administrative inspector what čl. 126 st. 2 tač. 1 says of
   every federal inspector, while the case of a cantonal inspector who applies a federal law is regulated in čl. 126 st. 2 tač. 2 by
   name. An analogy fills a gap, and there is none (`no_collision_article141`).
3. `article128CantonalLawOnly` (taken: false). ZOTU čl. 114 st. 2 tač. 1, which čl. 124 st. 4 also applies, itself sends an appeal
   against a cantonal inspector's decision under a federal law to the federal inspector. čl. 128 could be read as leaving that case to
   it (`no_collision_article128Narrow`). Not taken: čl. 128 names every decision of this inspection made under čl. 114 st. 1, draws no
   line by the law applied, and is the special rule for this inspection.

**ZUP čl. 224 st. 4**: 'O žalbi protiv prvostepenih rješenja kantonalnih organa uprave … donesenih na osnovu federalnih zakona …
rješavaju nadležni federalni organ uprave …'. It points the same way: a federal body, not the cantonal minister (`conflict_zup`).
ZUP čl. 2 lets a special federal law regulate a point otherwise, so on readings 1 and 2, where the ZOOU itself would allow the
cantonal minister, it is treated as giving way too; it does not make the result independent of them.

**Not used: the FBiH Zakon o inspekcijama (73/14) čl. 137 st. 2** (the director of the Federalna uprava decides appeals against
cantonal inspectors' decisions under federal law), which displaced ZOOU čl. 126 st. 2 tač. 2 for the inspections it covers (BIH-0451).
Its supervision is over legal persons, natural persons and citizens (čl. 2 tač. 3, tač. 5 b), not over municipal bodies of
administration, and administrative inspection is not among its inspections (čl. 25). Were it to apply, the appeal would again go to
a federal body and not to the cantonal minister. The canton's own Zakon o inspekcijama (4/09, 12/25) does not organise the
administrative inspection (čl. 50), so its čl. 152 on appeals does not apply.

An appeal has one second-instance body, so both provisions are duties on where it goes. Two legal orders, neither provision gives
way in words other than čl. 117: `unsettled_of_order_ne`. Whether the cantonal provision is void is not decided.
-/

namespace BihLaw.Findings.Bih1456

/-- The choices of the module comment; `taken` is all false. -/
structure Reading where
  reservationEvery : Bool
  article141Analogous : Bool
  article128CantonalLawOnly : Bool
  deriving DecidableEq, Repr

def taken : Reading := { reservationEvery := false, article141Analogous := false, article128CantonalLawOnly := false }

/-- Where the inspection was made. -/
inductive Inspected where
  | municipalBody
  /-- A legal person with public powers given by cantonal law (ZOOU čl. 144 st. 1 tač. 3). -/
  | publicPowersPerson
  | cantonalBody
  deriving DecidableEq, Repr

/-- A decision of the cantonal administrative inspection ordering measures (ZOTU čl. 114 st. 1, ZOOU čl. 126 st. 1). -/
structure Decision where
  inspected : Inspected
  /-- It concerns the application of a federal law; otherwise of a cantonal one. -/
  underFederalLaw : Bool
  /-- The head of the body, the mayor or the legal person appeals. -/
  appealed : Bool
  deriving DecidableEq, Repr

/-- Where the appeal goes. -/
inductive Body where
  | cantonalMinister
  | federalInspector
  | otherFederalBody
  deriving DecidableEq, Repr

def zotuSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 9/06, 6/20", article }

def zoouSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05", article }

def zupSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- ZOTU čl. 114 st. 2 tač. 1, read as taking decisions under a federal law out of čl. 128. -/
def leftToArticle114 (r : Reading) : Exception Decision :=
  { source := zotuSource "čl. 114 st. 2 tač. 1"
    holds := fun d => r.article128CantonalLawOnly = true ∧ d.underFederalLaw = true }

/-- ZOTU čl. 128 st. 1 (quoted above). Condition: an appeal against a decision of the cantonal administrative inspection made under
čl. 114 st. 1 (every `Decision`), whatever law it applies. Compliant: it goes to the cantonal minister of justice and
administration. The act in force on 7 October 2006 (čl. 141); this wording from 6/20, 19 March 2020. -/
def toCantonalMinister (r : Reading) : Norm Decision Body :=
  { source := zotuSource "čl. 128 st. 1"
    enacted := 20200319
    scope := fun d => d.appealed = true
    exceptions := [leftToArticle114 r]
    deontic := .duty fun _ b => b = .cantonalMinister }

/-- ZOOU čl. 117, read as reaching the administrative inspection. -/
def reservation (r : Reading) : Exception Decision :=
  { source := zoouSource "čl. 117"
    holds := fun _ => r.reservationEvery = true }

/-- ZOOU čl. 141 st. 1, applied by analogy to the cantonal administrative inspector. -/
def article141 (r : Reading) : Exception Decision :=
  { source := zoouSource "čl. 141 st. 1, čl. 144 st. 2"
    holds := fun _ => r.article141Analogous = true }

/-- ZOOU čl. 126 st. 2 tač. 2 with čl. 144 (quoted above). Conditions: an appeal against a decision of the cantonal administrative
inspector that concerns a federal law, made in the supervision of čl. 144 st. 1, which for federal law excludes cantonal bodies.
Compliant: it goes to the competent federal inspector. In force on 28 June 2005 (čl. 156). -/
def toFederalInspector (r : Reading) : Norm Decision Body :=
  { source := zoouSource "čl. 126 st. 2 tač. 2"
    enacted := 20050628
    scope := fun d => d.appealed = true ∧ d.underFederalLaw = true ∧ d.inspected ≠ .cantonalBody
    exceptions := [reservation r, article141 r]
    deontic := .duty fun _ b => b = .federalInspector }

/-- ZUP čl. 224 st. 4 (quoted above). Conditions: an appeal against a first-instance decision of a cantonal body of administration
(the cantonal ministry, whose inspection this is) made under a federal law. Compliant: a federal body decides. The exceptions are
the readings on which a special federal law, the ZOOU, regulates the point otherwise (ZUP čl. 2). -/
def toFederalBody (r : Reading) : Norm Decision Body :=
  { source := zupSource "čl. 224 st. 4"
    scope := fun d => d.appealed = true ∧ d.underFederalLaw = true
    exceptions := [reservation r, article141 r]
    deontic := .duty fun _ b => b ≠ .cantonalMinister }

theorem minister_applies (d : Decision) (ha : d.appealed = true) : (toCantonalMinister taken).applies d := by
  refine ⟨ha, ?_⟩
  intro e he
  simp only [toCantonalMinister, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun h => Bool.noConfusion h.1

theorem no_federal_exception (d : Decision) : ∀ e ∈ [reservation taken, article141 taken], ¬ e.holds d := by
  intro e he
  simp only [List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> exact fun h => Bool.noConfusion h

theorem collide_of (d : Decision) (ha : d.appealed = true) (hf : d.underFederalLaw = true)
    (hi : d.inspected ≠ .cantonalBody) : Collide (toCantonalMinister taken) (toFederalInspector taken) d :=
  ⟨minister_applies d ha, ⟨⟨ha, hf, hi⟩, no_federal_exception d⟩, fun _ ⟨h1, h2⟩ => Body.noConfusion (h1.symm.trans h2)⟩

/-- The cantonal administrative inspection finds that a municipal service in Grude breaks the time limits of the FBiH Zakon o upravnom
postupku and orders it, by a decision, to remove the irregularity (ZOTU čl. 113 tač. 1, 114 st. 1). The mayor appeals. -/
def witness : Decision := { inspected := .municipalBody, underFederalLaw := true, appealed := true }

/-- ZOTU čl. 128 st. 1 sends the mayor's appeal to the cantonal minister, ZOOU čl. 126 st. 2 tač. 2 to the competent federal
inspector, because the decision applies a federal law. On the readings `taken`. -/
theorem conflict : GenuineConflict (toCantonalMinister taken) (toFederalInspector taken) :=
  ⟨witness, collide_of witness rfl rfl (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same case against ZUP čl. 224 st. 4. -/
theorem conflict_zup : GenuineConflict (toCantonalMinister taken) (toFederalBody taken) :=
  ⟨witness, ⟨minister_applies witness rfl, ⟨⟨rfl, rfl⟩, no_federal_exception witness⟩, fun _ ⟨h1, h2⟩ => h2 h1⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Reading 1: the reservation of ZOOU čl. 117 covers the administrative inspection. -/
theorem no_collision_reservationEvery (r : Reading) (h : r.reservationEvery = true) (d : Decision) :
    ¬ Collide (toCantonalMinister r) (toFederalInspector r) d :=
  not_collide_of_defeated_right ⟨reservation r, List.mem_cons_self .., h⟩

/-- Reading 2: ZOOU čl. 141 by analogy. -/
theorem no_collision_article141 (r : Reading) (h : r.article141Analogous = true) (d : Decision) :
    ¬ Collide (toCantonalMinister r) (toFederalInspector r) d :=
  not_collide_of_defeated_right ⟨article141 r, List.mem_cons_of_mem _ (List.mem_cons_self ..), h⟩

/-- Reading 3: ZOTU čl. 128 only for decisions under cantonal law. -/
theorem no_collision_article128Narrow (r : Reading) (h : r.article128CantonalLawOnly = true) (d : Decision) :
    ¬ Collide (toCantonalMinister r) (toFederalInspector r) d := fun hc =>
  not_collide_of_defeated_left ⟨leftToArticle114 r, List.mem_cons_self .., h, hc.2.1.1.2.1⟩ hc

/-- Control: a decision under cantonal law. -/
theorem no_collision_cantonal_law (r : Reading) (d : Decision) (h : d.underFederalLaw = false) :
    ¬ Collide (toCantonalMinister r) (toFederalInspector r) d :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.1)

end BihLaw.Findings.Bih1456
