import BihLaw.Findings.Bih1652

/-!
# BIH-1657: width of a public transport stop or platform in Kanton Sarajevo: down to 140 cm by exception (KS Uredba 5/00 Prilog tač. 2.1) vs at least 200 cm (FBiH Uredba 48/09 čl. 37 st. 1 tač. 1)

Formalized in MH-1218. Sources are those of BIH-1652.

* KS Prilog tač. 2.1: 'Stajališta putnika (peroni) za sredstva javnog prometa moraju biti dovoljno velika, širine najmanje 200 cm …
  Izuzetno, ukoliko postoje prostorne mogućnosti, širina stajališta može biti uža, ali ne uža od 140 cm.'
* FBiH čl. 37 st. 1: 'Stanica i peron moraju omogućavati ispunjavanje sljedećih uvjeta, odnosno imati: 1) dužinu stanice, odnosno perona
  najmanje jednaku dužini prometnog sredstva (autobus, tramvaj, trolejbus i voz) …, a širinu najmanje 200 cm'; čl. 5 st. 2 tač. 9 names
  bus, trolleybus and tram stops and railway platforms; čl. 44 st. 1 tač. 9 podtač. 3 applies čl. 37 to them.

**A permission.** 'Može biti uža' is leave in words, not a second minimum: the same point has the minimum of 200 cm in its first sentence.

**The condition** 'ukoliko postoje prostorne mogućnosti' is an open term: the permit authority judges the site. As printed it asks that
there *is* room, which makes little sense for a narrower stop; it is probably a slip for 'ne postoje'. The theorem `conflict` takes the
words as printed; `conflict_if_slip` proves the same on the corrected reading. On either reading there is a conflict at the stops that meet
the condition.

**Federal exceptions.** Čl. 37 has none for the width (tač. 2 has one for the height, and it refers to special railway rules for that only).
Čl. 52 (heritage) and 53 (protected nature) are encoded. Čl. 1 st. 2 protects conditions of a *greater* degree of accessibility; leave to
build a narrower stop is not one.

**Priority.** Two legal orders, no clause in either act on the other.
-/

namespace BihLaw.Findings.Bih1657

open BihLaw BihLaw.Findings.Bih1652

structure Stop where
  /-- a stop or platform for buses, trolleybuses, trams or trains in public transport (KS tač. 2.1; čl. 5 st. 2 tač. 9). -/
  publicTransport : Bool
  /-- reconstruction of heritage with the consent of čl. 52. -/
  heritageDeparture : Bool
  /-- čl. 53 st. 1. -/
  natureProtected : Bool
  deriving DecidableEq, Repr

/-- 'ukoliko postoje prostorne mogućnosti' (KS tač. 2.1). -/
def room : OpenTerm Stop :=
  { term := "ukoliko postoje prostorne mogućnosti"
    source := cantonSrc "Prilog tač. 2.1"
    decidedBy := "the authority deciding on the urban-planning consent and the building permit, under court review"
    why := "the decree gives no measure of the room a site must have" }

/-- KS tač. 2.1, second sentence. Conditions encoded: a public transport stop, and the open term as printed. Allowed: a width from
140 cm. -/
def cantonal : Norm Stop Nat :=
  { source := cantonSrc "Prilog tač. 2.1"
    enacted := 20000411
    scope := fun s => s.publicTransport = true ∧ room.Holds s
    deontic := .permission fun _ w => 140 ≤ w }

/-- The same with the condition read as 'ukoliko ne postoje prostorne mogućnosti'. -/
def cantonalCorrected : Norm Stop Nat :=
  { cantonal with scope := fun s => s.publicTransport = true ∧ ¬ room.Holds s }

/-- Čl. 37 st. 1 tač. 1. Condition encoded: a public transport stop or platform; exceptions of čl. 52 and 53. -/
def federal : Norm Stop Nat :=
  { source := decreeSrc "čl. 37 st. 1 tač. 1"
    enacted := 20090804
    scope := fun s => s.publicTransport = true
    exceptions :=
      [{ source := decreeSrc "čl. 52", holds := fun s => s.heritageDeparture = true },
       { source := decreeSrc "čl. 53 st. 1", holds := fun s => s.natureProtected = true }]
    deontic := .duty fun _ w => 200 ≤ w }

/-- A new tram stop in a street. -/
def witness : Stop := { publicTransport := true, heritageDeparture := false, natureProtected := false }

theorem federal_governs : federal.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [federal, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> exact Bool.noConfusion

/-- The witness in words: a new tram stop in Kanton Sarajevo, 150 cm wide, at a site that the authority finds to meet the condition of the
exception. Tač. 2.1 allows it, čl. 37 st. 1 tač. 1 requires 200 cm. -/
theorem conflict (h : Determined [room] witness) : GenuineConflict cantonal federal :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h room (List.mem_cons_self _ _)⟩, federal_governs, 150, by decide, by decide⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same where the condition is read as the lack of room and the authority finds that there is none. -/
theorem conflict_if_slip (h : ¬ room.Holds witness) : GenuineConflict cantonalCorrected federal :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h⟩, federal_governs, 150, by decide, by decide⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1657
