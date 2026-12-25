import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1453: the form and content of an inspector's identity card in Zapadnohercegovački kanton: prescribed by the Federal Minister of Justice (FBiH Zakon o organizaciji organa uprave čl. 120 st. 2) vs by the cantonal minister of justice and administration (Zakon o organizaciji tijela uprave čl. 108 st. 2)

Formalized in MH-1044. Federal law ("ZOOU"): 35/05. Cantonal law ("ZOTU"): Narodne novine Županije Zapadnohercegovačke 9/06, 6/20.

The norms.
* ZOOU čl. 120: 'Inspektor ima iskaznicu, kojom dokazuje svoje službeno svojstvo, identitet i ovlaštenja predviđena zakonom.
  Federalni ministar pravde propisuje oblik i sadržaj iskaznice, a iskaznicu inspektoru izdaje rukovodilac organa uprave u čijoj
  je nadležnosti pojedina inspekcija.'
* ZOTU čl. 108: the same words, but 'Ministar pravosuđa i uprave Županije propisuje oblik i sadržaj iskaznice'.
Both laws give the inspector one card, issued by the same person; they name different ministers to fix its one form and content.

Why the federal norm reaches cantonal and municipal inspectors: the ZOOU governs the bodies of administration 'na svim nivoima
vlasti u Federaciji' (čl. 1, 2); its chapter on inspection speaks of cantonal and municipal inspectors by name (čl. 126 st. 2,
132 st. 2, 135, 136); the cantonal administrative inspection 'postupa u skladu sa odredbama čl. od 117. do 143.' (čl. 144 st. 2);
and the cantons had to align their own rules on administration with it (čl. 154).

**The reading** (`Reading`). ZOOU čl. 117: 'Odredbe čl. od 118. do 134. ovog Zakona primjenjuju se na
inspekcije koje su organizirane u organima uprave, kao i na inspekcije organizirane u okviru posebnih uprava za inspekcije, ali
samo u pitanjima koja zakonom o organiziranju tih inspekcija nisu drugačije uređena.' ZOTU čl. 105 says the same of its own
čl. 106 to 123. Which inspections are 'tih inspekcija'?
* `specialAdministrations` (taken): those in special administrations, the last named. čl. 18 st. 2 (ZOTU čl. 17 st. 2) draws the same
  line: 'inspekcije organa uprave, kao i inspekcije koje su posebnim zakonom organizirane u okviru posebnih uprava za
  inspekcije'; only the second have a law that organises them. For an inspection inside an ordinary body of administration
  čl. 120 then applies without reservation: `conflict`.
* `everyInspection`: the reservation covers both groups. The ZOTU organises the administrative inspection (čl. 124, 125) and
  gives it čl. 108 (čl. 124 st. 4); for municipal inspectors the canton's Zakon o inspekcijama (4/09, 12/25) čl. 189 applies its
  chapter IV, with čl. 49 st. 2 (a rulebook of the same cantonal minister), 'shodno'. If these are laws on the organisation of
  those inspections, the federal norm gives way and nothing collides (`no_collision_everyInspection`).
The text does not settle it for these two. **Added after the cross-check (MH-1351):** an inspection inside another cantonal ministry
that no law organising it gives a card rule of its own (`Seat.otherMinistry`). The FBiH Zakon o matičnim knjigama (37/12) čl. 72
st. 4 gives the cantonal ministry the inspection of the registers, and st. 7 gives its inspectors the powers of the ZOOU; the ZOTU does
not organise that inspection. There the federal norm governs on both readings, so `conflict` holds for each `Reading`;
`conflict_administrative` and `conflict_municipal` rest on the narrow one.

Outside the conflict on either reading: the inspectors of the Županijska uprava za inspekcijske poslove, a special administration
whose own law regulates the card (Zakon o inspekcijama čl. 49; `no_collision_zupanijskaUprava`).

Modelling choices. The situation type holds the four kinds of inspector named above; inspections a separate cantonal law
organises inside a ministry (education) are not in it, for either norm. Conduct: which minister's regulation fixes the form and
content of the card. The ministers' regulations are not in the corpus; no difference between their contents is claimed.
Two legal orders, neither norm yields to the other's act in its words beyond čl. 117: `unsettled_of_order_ne`. Whether the
cantonal provision is void is not decided.
-/

namespace BihLaw.Findings.Bih1453

/-- Which inspections the reservation of ZOOU čl. 117 (and of ZOTU čl. 105) is about. -/
inductive Reading where
  | specialAdministrations
  | everyInspection
  deriving DecidableEq, Repr

/-- Where the inspector works. -/
inductive Seat where
  /-- The Županijska uprava za inspekcijske poslove, a special administration for inspections. -/
  | zupanijskaUprava
  /-- The Županijska upravna inspekcija in the cantonal Ministry of Justice and Administration (ZOTU čl. 124). -/
  | administrativeInspection
  /-- Another cantonal ministry, for an inspection no law organising it gives a card rule of its own (registers of births, marriages and
  deaths: FBiH Zakon o matičnim knjigama čl. 72 st. 4, 7). -/
  | otherMinistry
  /-- A municipal or city service. -/
  | municipal
  deriving DecidableEq, Repr

/-- The identity card of an inspector in the canton. -/
structure Card where
  seat : Seat
  deriving DecidableEq, Repr

/-- The minister whose regulation fixes the form and content of the card. -/
inductive Minister where
  | federalJustice
  | cantonalJustice
  deriving DecidableEq, Repr

def zoouSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05", article }

def zotuSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 9/06, 6/20", article }

/-- ZOOU čl. 117 (quoted above): the law organising the inspection regulates the card otherwise. For the Županijska uprava that is
Zakon o inspekcijama čl. 49 st. 2, on both readings; for the administrative and municipal inspections (ZOTU čl. 124 with 108; Zakon o
inspekcijama čl. 189 with 49) only on the wide reading; for `otherMinistry` there is none. -/
def regulatedOtherwise (r : Reading) : Exception Card :=
  { source := zoouSource "čl. 117"
    holds := fun k => k.seat = .zupanijskaUprava ∨
      (r = .everyInspection ∧ (k.seat = .administrativeInspection ∨ k.seat = .municipal)) }

/-- ZOTU čl. 105, the same reservation towards the law organising the inspection, which here can only be the Zakon o inspekcijama
(čl. 49, for municipal inspectors through čl. 189); the administrative inspection is organised by the ZOTU itself. -/
def cantonalReservation (r : Reading) : Exception Card :=
  { source := zotuSource "čl. 105"
    holds := fun k => k.seat = .zupanijskaUprava ∨ (r = .everyInspection ∧ k.seat = .municipal) }

/-- ZOOU čl. 120 st. 2 (quoted above). Condition: an inspector's card (every `Card`). Compliant: the Federal Minister of Justice
prescribes its form and content. In force on 28 June 2005 (čl. 156). -/
def federalForm (r : Reading) : Norm Card Minister :=
  { source := zoouSource "čl. 120 st. 2"
    enacted := 20050628
    scope := fun _ => True
    exceptions := [regulatedOtherwise r]
    deontic := .duty fun _ m => m = .federalJustice }

/-- ZOTU čl. 108 st. 2 (quoted above). Condition: an inspector's card (every `Card`). Compliant: the cantonal minister prescribes
its form and content. In force on 7 October 2006 (čl. 141). -/
def cantonalForm (r : Reading) : Norm Card Minister :=
  { source := zotuSource "čl. 108 st. 2"
    enacted := 20061007
    scope := fun _ => True
    exceptions := [cantonalReservation r]
    deontic := .duty fun _ m => m = .cantonalJustice }

/-- Every inspector outside the special administration, on the narrow reading of the reservation. -/
theorem collide_of (k : Card) (h : k.seat ≠ .zupanijskaUprava) :
    Collide (federalForm .specialAdministrations) (cantonalForm .specialAdministrations) k := by
  refine ⟨⟨trivial, ?_⟩, ⟨trivial, ?_⟩, fun _ ⟨h1, h2⟩ => Minister.noConfusion (h1.symm.trans h2)⟩
  · intro e he
    simp only [federalForm, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    rintro (hs | hr)
    · exact h hs
    · exact Reading.noConfusion hr.1
  · intro e he
    simp only [cantonalForm, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    rintro (hs | hr)
    · exact h hs
    · exact Reading.noConfusion hr.1

/-- An inspector of the registers of births, marriages and deaths in the canton's Ministry of the Interior gets the card of an inspector. -/
def witness : Card := { seat := .otherMinistry }

/-- The form and content of the witness's one card are for the Federal Minister of Justice under ZOOU čl. 120 st. 2 and for the cantonal
minister of justice and administration under ZOTU čl. 108 st. 2, however the reservation of čl. 117 is read. -/
theorem conflict (r : Reading) : GenuineConflict (federalForm r) (cantonalForm r) := by
  refine ⟨witness, ⟨⟨trivial, ?_⟩, ⟨trivial, ?_⟩, fun _ ⟨h1, h2⟩ => Minister.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [federalForm, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    rintro (hs | ⟨_, hs | hs⟩) <;> exact Seat.noConfusion hs
  · intro e he
    simp only [cantonalForm, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    rintro (hs | ⟨_, hs⟩) <;> exact Seat.noConfusion hs

/-- A cantonal administrative inspector is appointed in the Ministry of Justice and Administration in Široki Brijeg and gets the
card of an inspector. -/
def administrativeWitness : Card := { seat := .administrativeInspection }

/-- On the narrow reading: that card is for the Federal Minister of Justice under ZOOU čl. 120 st. 2 (applied to the
cantonal administrative inspection by čl. 144 st. 2) and for the cantonal minister under ZOTU čl. 108 st. 2 (applied to it by
čl. 124 st. 4). -/
theorem conflict_administrative : GenuineConflict (federalForm .specialAdministrations) (cantonalForm .specialAdministrations) :=
  ⟨administrativeWitness, collide_of administrativeWitness (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for a municipal inspector, on the narrow reading. -/
theorem conflict_municipal :
    GenuineConflictAt (federalForm .specialAdministrations) (cantonalForm .specialAdministrations) { seat := .municipal } :=
  ⟨collide_of _ (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The other reading: the federal norm gives way for the administrative and the municipal inspections. -/
theorem no_collision_everyInspection (k : Card) (h : k.seat = .administrativeInspection ∨ k.seat = .municipal) :
    ¬ Collide (federalForm .everyInspection) (cantonalForm .everyInspection) k :=
  not_collide_of_defeated_left ⟨regulatedOtherwise .everyInspection, List.mem_cons_self .., Or.inr ⟨rfl, h⟩⟩

/-- Control: the inspectors of the Županijska uprava, on both readings. -/
theorem no_collision_zupanijskaUprava (r : Reading) (k : Card) (h : k.seat = .zupanijskaUprava) :
    ¬ Collide (federalForm r) (cantonalForm r) k :=
  not_collide_of_defeated_left ⟨regulatedOtherwise r, List.mem_cons_self .., Or.inl h⟩

end BihLaw.Findings.Bih1453
