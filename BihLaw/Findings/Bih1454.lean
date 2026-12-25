import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1454: the content and keeping of the inspectors' record of inspections in Zapadnohercegovački kanton: prescribed by the federal ministers (FBiH Zakon o organizaciji organa uprave čl. 131 st. 2) vs by the cantonal ministers (Zakon o organizaciji tijela uprave čl. 119 st. 2)

Formalized in MH-1044. Federal law ("ZOOU"): 35/05. Cantonal law ("ZOTU"): Narodne novine Županije Zapadnohercegovačke 9/06, 6/20.

The norms.
* ZOOU čl. 131: 'O svim izvršenim inspekcijskim pregledima i preduzetim upravnim mjerama iz čl. 125. i 130. ovog Zakona inspektor
  je dužan voditi evidenciju. Federalni ministri, svaki u oblasti iz svoje nadležnosti, propisuju sadržaj i način vođenja
  evidencije iz stava 1. ovog člana.'
* ZOTU čl. 119: the same duty, and 'Županijski ministri, svaki u oblasti iz svoje nadležnosti, propisuju sadržaj i način vođenja
  evidencije iz stavka 1. ovoga članka.'
Each law has one record, kept by the inspector, of all inspections made; they name different ministers to fix its content and
the way it is kept.

**The readings the result rests on** (`Reading`).
1. 'svaki u oblasti iz svoje nadležnosti' (`Field`).
   * `subjectMatter` (taken): the words divide the task among the federal ministers by subject (trade, health, administration).
     The record of st. 2 is 'evidencija iz stava 1.', which every 'inspektor' keeps, and the ZOOU says so where it means one level
     only (čl. 126 st. 2, 132 st. 2). A field in which no federal minister has any competence stays outside
     (`no_collision_cantonal_field`).
   * `federalInspections`: they confine the ministers to the federal inspections and leave the canton its own record. Then nothing
     collides (`no_collision_federalInspections`).
2. The reservation of ZOOU čl. 117, '… ali samo u pitanjima koja zakonom o organiziranju tih inspekcija nisu drugačije uređena'
   (`Reservation`; the same question as in BIH-1453). It decides only the administrative inspection, which the ZOTU itself
   organises (čl. 124, 125, with čl. 119 through čl. 124 st. 4). For municipal inspectors the result does not depend on it
   (`conflict` holds for both): no cantonal law organising their inspection regulates the record. The canton's Zakon o
   inspekcijama (4/09, 12/25) čl. 189 applies to them chapters I, II, IV, VI, VII, VIII, X and XI, not chapter III, where čl. 30 on the
   record stands; and the ZOTU, which leaves municipal bodies to a decision of the mayor (čl. 45, 46), has only the general
   rules on inspection.

Outside the conflict on every reading: the Županijska uprava za inspekcijske poslove, a special administration whose own law gives
the record to a rulebook of its director (Zakon o inspekcijama čl. 30 st. 3; `no_collision_zupanijskaUprava`).

Modelling choices. The situation type holds these three kinds of inspector and, since the cross-check (MH-1351), that of another cantonal ministry; an inspection a separate cantonal law organises inside
a ministry (education) is not in it. Conduct: whose regulation fixes the content and keeping of the record. The regulations are
not in the corpus: no difference between them is claimed, and an inspector could keep a record that satisfies both. What
cannot be is that each law's minister is the one who prescribes. Two legal orders, neither norm yields to the other:
`unsettled_of_order_ne`. Whether the cantonal provision is void is not decided.
-/

namespace BihLaw.Findings.Bih1454

/-- 'svaki u oblasti iz svoje nadležnosti' (ZOOU čl. 131 st. 2). -/
inductive Field where
  | subjectMatter
  | federalInspections
  deriving DecidableEq, Repr

/-- Which inspections the reservation of ZOOU čl. 117 is about: those in special administrations only, or every inspection. -/
inductive Reservation where
  | specialAdministrations
  | everyInspection
  deriving DecidableEq, Repr

structure Reading where
  field : Field
  reservation : Reservation
  deriving DecidableEq, Repr

/-- Where the inspector works. None is a federal inspector. -/
inductive Seat where
  /-- The Županijska uprava za inspekcijske poslove, a special administration for inspections. -/
  | zupanijskaUprava
  /-- The Županijska upravna inspekcija in the cantonal Ministry of Justice and Administration (ZOTU čl. 124). -/
  | administrativeInspection
  /-- Another cantonal ministry, for an inspection no law organising it gives a record rule of its own (registers of births, marriages
  and deaths: FBiH Zakon o matičnim knjigama, 37/12, čl. 72 st. 4, 7). Added after the cross-check (MH-1351). -/
  | otherMinistry
  /-- A municipal or city service. -/
  | municipal
  deriving DecidableEq, Repr

/-- An inspection carried out in the canton, to be entered in the inspector's record. -/
structure Inspection where
  seat : Seat
  /-- Its subject is in the competence of a federal minister. -/
  federalMinisterField : Bool
  /-- Its subject is in the competence of a cantonal minister. -/
  cantonalMinisterField : Bool
  deriving DecidableEq, Repr

/-- Whose regulation fixes the content and keeping of the record. -/
inductive Prescriber where
  | federalMinister
  | cantonalMinister
  | other
  deriving DecidableEq, Repr

def zoouSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05", article }

def zotuSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 9/06, 6/20", article }

/-- ZOOU čl. 117: the law organising the inspection regulates the record otherwise. The Županijska uprava: Zakon o inspekcijama
čl. 30 st. 3. The administrative inspection: the ZOTU, on the wide reading. Municipal inspectors and
`otherMinistry`: no such law. -/
def regulatedOtherwise (r : Reading) : Exception Inspection :=
  { source := zoouSource "čl. 117"
    holds := fun i => i.seat = .zupanijskaUprava ∨
      (r.reservation = .everyInspection ∧ i.seat = .administrativeInspection) }

/-- ZOTU čl. 105: 'Odredbe čl. 106. do 123. ovoga Zakona, primjenjuju se … ali samo u pitanjima koja zakonom o organiziranju tih
inspekcija nisu drukčije uređena.' Only the Zakon o inspekcijama čl. 30 st. 3 does so for the record. -/
def cantonalReservation : Exception Inspection :=
  { source := zotuSource "čl. 105"
    holds := fun i => i.seat = .zupanijskaUprava }

/-- ZOOU čl. 131 st. 2 with st. 1 (quoted above). Conditions: an inspection carried out, in the field of a federal minister; on the
other reading of these words also a federal inspection, which no `Inspection` is. Compliant: a federal minister prescribes the
content and keeping of the record. In force on 28 June 2005 (čl. 156). -/
def federalRecord (r : Reading) : Norm Inspection Prescriber :=
  { source := zoouSource "čl. 131 st. 2"
    enacted := 20050628
    scope := fun i => i.federalMinisterField = true ∧ r.field = .subjectMatter
    exceptions := [regulatedOtherwise r]
    deontic := .duty fun _ p => p = .federalMinister }

/-- ZOTU čl. 119 st. 2 with st. 1 (quoted above). Condition: an inspection carried out, in the field of a cantonal minister.
Compliant: a cantonal minister prescribes the content and keeping of the record. In force on 7 October 2006 (čl. 141). -/
def cantonalRecord : Norm Inspection Prescriber :=
  { source := zotuSource "čl. 119 st. 2"
    enacted := 20061007
    scope := fun i => i.cantonalMinisterField = true
    exceptions := [cantonalReservation]
    deontic := .duty fun _ p => p = .cantonalMinister }

theorem collide_of (r : Reading) (i : Inspection) (hr : r.field = .subjectMatter)
    (hf : i.federalMinisterField = true) (hc : i.cantonalMinisterField = true) (hs : i.seat ≠ .zupanijskaUprava)
    (ha : r.reservation = .everyInspection → i.seat ≠ .administrativeInspection) :
    Collide (federalRecord r) cantonalRecord i := by
  refine ⟨⟨⟨hf, hr⟩, ?_⟩, ⟨hc, ?_⟩, fun _ ⟨h1, h2⟩ => Prescriber.noConfusion (h1.symm.trans h2)⟩
  · intro e he
    simp only [federalRecord, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    rintro (h | ⟨h1, h2⟩)
    · exact hs h
    · exact ha h1 h2
  · intro e he
    simp only [cantonalRecord, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact hs

/-- A municipal inspector in the canton carries out an inspection under a federal law that authorises municipal inspectors (ZOOU
čl. 126 st. 2 tač. 3 and čl. 135 provide for such laws), in a field in which both levels have a minister. -/
def witness : Inspection := { seat := .municipal, federalMinisterField := true, cantonalMinisterField := true }

/-- The record in which the witness is entered is for the federal minister of the field to prescribe under ZOOU čl. 131 st. 2 and for
the cantonal one under ZOTU čl. 119 st. 2, however the reservation of čl. 117 is read. -/
theorem conflict (v : Reservation) : GenuineConflict (federalRecord ⟨.subjectMatter, v⟩) cantonalRecord :=
  ⟨witness, collide_of _ witness rfl rfl rfl (by decide) (fun _ => by decide),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- An inspection by the register inspector of the canton's Ministry of the Interior: both levels have a minister of the interior. -/
def ministryWitness : Inspection := { seat := .otherMinistry, federalMinisterField := true, cantonalMinisterField := true }

/-- The same conflict there, however the reservation is read (the witness of the cross-check). -/
theorem conflict_ministry (v : Reservation) :
    GenuineConflictAt (federalRecord ⟨.subjectMatter, v⟩) cantonalRecord ministryWitness :=
  ⟨collide_of _ ministryWitness rfl rfl rfl (by decide) (fun _ => by decide),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- An inspection by the cantonal administrative inspection: its field, the work of the bodies of administration, belongs to the
Federal Minister of Justice (ZOOU čl. 137, 148) and to the cantonal minister of justice and administration (ZOTU čl. 124, 134). -/
def administrativeWitness : Inspection :=
  { seat := .administrativeInspection, federalMinisterField := true, cantonalMinisterField := true }

/-- The same conflict for the administrative inspection, on the narrow reading of the reservation only. -/
theorem conflict_administrative :
    GenuineConflictAt (federalRecord ⟨.subjectMatter, .specialAdministrations⟩) cantonalRecord administrativeWitness :=
  ⟨collide_of _ administrativeWitness rfl rfl rfl (by decide) (fun h => Reservation.noConfusion h),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The other reading of 'svaki u oblasti iz svoje nadležnosti'. -/
theorem no_collision_federalInspections (v : Reservation) (i : Inspection) :
    ¬ Collide (federalRecord ⟨.federalInspections, v⟩) cantonalRecord i :=
  fun h => Field.noConfusion h.1.1.2

/-- Control: a field in which no federal minister has competence. -/
theorem no_collision_cantonal_field (r : Reading) (i : Inspection) (h : i.federalMinisterField = false) :
    ¬ Collide (federalRecord r) cantonalRecord i :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.1)

/-- Control: the administrative inspection on the wide reading of the reservation. -/
theorem no_collision_administrative_wide (f : Field) (i : Inspection) (h : i.seat = .administrativeInspection) :
    ¬ Collide (federalRecord ⟨f, .everyInspection⟩) cantonalRecord i :=
  not_collide_of_defeated_left ⟨regulatedOtherwise ⟨f, .everyInspection⟩, List.mem_cons_self .., Or.inr ⟨rfl, h⟩⟩

/-- Control: the Županijska uprava, on every reading. -/
theorem no_collision_zupanijskaUprava (r : Reading) (i : Inspection) (h : i.seat = .zupanijskaUprava) :
    ¬ Collide (federalRecord r) cantonalRecord i :=
  not_collide_of_defeated_left ⟨regulatedOtherwise r, List.mem_cons_self .., Or.inl h⟩

end BihLaw.Findings.Bih1454
