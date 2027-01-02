import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0165: obstructing the inspection of contribution payments in Brčko: 2.000 to 5.000 KM (čl. 88 tač. 3) vs 500 to 1.000 KM (čl. 90 tač. 2)

Zakon o zdravstvenom osiguranju Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20, the official consolidated text, with 14/24
applied in `corpus/`; 14/24 touched none of the articles used here). Formalized in MH-3122.

The law: 'Novčanom kaznom u iznosu od 2.000 KM do 5.000 KM biće kažnjeno pravno/fizičko lice za prekršaj u slijedećim slučajevima: … 3.ako onemogući pregled i nadzor ili
finansijsku kontrolu poslovanja (član 79, stav1).' (čl. 88). 'Novčanom kaznom u iznosu od 500 KM do 1.000 KM kazniće se za prekršaj lice: … 2. ako onemogući inspekciju i nadzor
ili finansijsku kontrolu poslovanja (član 79).' (čl. 90). 'Pregled poslovnih knjiga s ciljem kontrole obračuna i uplate doprinosa … vrši nadležna inspekcijska služba Direkcije za
finansije Distrikta' (čl. 79 st. 1). 'Fond zdravstvenog osiguranja kontroliše redovnost plaćanja doprinosa … svih obveznika doprinosa.' (čl. 79 st. 2).

One misdemeanour or two. Brčko Zakon o prekršajima (24/07, 6/12, 11/12, 29/16, 6/22) čl. 14 st. 1 has a fine fixed for each of several misdemeanours, also by one act. A misdemeanour
is the breach of the public order or of rules on economic and financial operations (čl. 3 st. 1). Both points punish the same obstruction of the same inspection of čl. 79 st. 1 by the same person, so
there is one, described twice, and the one fine is bound by both ranges. Were they two, nothing would collide: `no_collision_if_two`.

Which control čl. 90 means (`Reading`).
* `sameControl` (taken): 'inspekcija' and 'finansijska kontrola poslovanja' are the inspection of the books of čl. 79 st. 1. Only st. 1 speaks of an inspection service and of business books; st. 2
  has the Fund follow whether contributions are paid. So both points have the same cases, and the shorter citation in čl. 90 only locates the rule (as in BIH-0274).
* `bothControls`: čl. 90 also covers obstructing the Fund's control of st. 2. Then čl. 88 is strictly narrower and prevails for the inspection: `settled_if_both_controls`. Čl. 90 would keep the
  Fund's control. No words exclude this reading: it is the main doubt.
* `ownContributions`: 'lice' in čl. 90 is the one who must pay the contribution itself, as in its tač. 1 ('koji je obavezno samo uplatiti'), and the whole čl. 79 is meant. The conditions then cross
  and the conflict is genuine: `conflict_if_own_contributions`, also where čl. 88 is kept to employers, as its tač. 1 and 2 might suggest (`conflict_if_roles`).

Other choices.
* 'Pravno/fizičko lice' and 'lice' are both every person. The responsible person of a legal person is fined only where the provision says so (Zakon o prekršajima čl. 10 st. 1); čl. 89 st. 2 and 92
  st. 2 do, čl. 88 and 90 do not.
* Mitigation (Zakon o prekršajima čl. 12 st. 3) lets the court go below the range in particularly mitigating circumstances: written into both duties, with the floor of 30 KM of st. 4. It meets both
  ranges (`no_collision_if_mitigated`), so the witness has no such circumstances. Nor has the witness those of a reprimand (čl. 17) or a conditional sentence (čl. 15): `otherSanction` is false.
* One act, no clause on priority.
-/

namespace BihLaw.Findings.Bih0165

/-- One obstruction of a control, and the person who obstructs. -/
structure Case where
  /-- The inspection service of the Direkcija za finansije is kept from examining the books (čl. 79 st. 1). -/
  obstructsInspection : Bool
  /-- The Fund is kept from controlling whether contributions are paid (čl. 79 st. 2). -/
  obstructsFund : Bool
  /-- The person owes contributions for employees (čl. 77 tač. a). -/
  employer : Bool
  /-- The person must pay the contribution itself (čl. 77 tač. b, čl. 90 tač. 1). -/
  paysOwn : Bool
  /-- Particularly mitigating circumstances (Zakon o prekršajima čl. 12 st. 3). -/
  mitigated : Bool
  /-- The court finds grounds for a reprimand or a conditional sentence (Zakon o prekršajima čl. 15, 17). -/
  otherSanction : Bool
  deriving Repr

/-- A fine in KM. -/
abbrev FineKM := Nat

inductive Reading where
  | sameControl
  | bothControls
  | ownContributions
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o zdravstvenom osiguranju Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 14/24", article }

/-- A range as it binds the court: within it, or below it with particularly mitigating circumstances, never under 30 KM. -/
def within (lo hi : Nat) (s : Case) (fine : FineKM) : Prop :=
  fine ≤ hi ∧ (lo ≤ fine ∨ (s.mitigated = true ∧ 30 ≤ fine))

/-- Čl. 88 tač. 3, quoted above. Conditions: any legal or natural person obstructs the inspection of čl. 79 st. 1; a fine is imposed. -/
def heavier : Norm Case FineKM :=
  { source := src "čl. 88 tač. 3"
    scope := fun s => s.otherSanction = false ∧ s.obstructsInspection = true
    deontic := .duty fun s c => within 2000 5000 s c }

/-- The cases of čl. 90 tač. 2 on a reading. -/
def Reading.covers : Reading → Case → Prop
  | .sameControl, s => s.obstructsInspection = true
  | .bothControls, s => s.obstructsInspection = true ∨ s.obstructsFund = true
  | .ownContributions, s => s.paysOwn = true ∧ (s.obstructsInspection = true ∨ s.obstructsFund = true)

/-- Čl. 90 tač. 2, quoted above. Conditions: a person obstructs the control (on reading `r`); a fine is imposed. -/
def lighter (r : Reading) : Norm Case FineKM :=
  { source := src "čl. 90 tač. 2"
    scope := fun s => s.otherSanction = false ∧ r.covers s
    deontic := .duty fun s c => within 500 1000 s c }

/-- Witness: a self-employed person with one employee locks the inspectors out of the books. -/
def witness : Case :=
  { obstructsInspection := true, obstructsFund := false, employer := true, paysOwn := true, mitigated := false, otherSanction := false }

theorem no_common_fine (s : Case) (h : s.mitigated = false) (c : FineKM) : ¬ (within 2000 5000 s c ∧ within 500 1000 s c) := by
  intro ⟨⟨_, h1⟩, ⟨h2, _⟩⟩
  rcases h1 with h1 | ⟨h1, _⟩
  · exact absurd (Nat.le_trans h1 h2) (by decide)
  · rw [h] at h1; exact Bool.noConfusion h1

/-- The witness in words: a self-employed person who has one employee owes contributions for both (čl. 77 tač. a and b) and keeps the inspection service of the Direkcija za finansije from examining the
books (čl. 79 st. 1). There are no particularly mitigating circumstances. Čl. 88 tač. 3 has the court fine this obstruction with at least 2.000 KM, čl. 90 tač. 2 with at most 1.000 KM. One act, the same
conditions, no clause on priority. -/
theorem conflict : GenuineConflict heavier (lighter .sameControl) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, no_common_fine witness rfl⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Only the Fund's control is obstructed. -/
def fundOnly : Case := { witness with obstructsInspection := false, obstructsFund := true }

/-- An employer that owes nothing for itself. -/
def employerOnly : Case := { witness with paysOwn := false }

/-- The main doubt: if čl. 90 also covers the Fund's control, čl. 88 is the special rule for the inspection and prevails. -/
theorem settled_if_both_controls : Settled heavier (lighter .bothControls) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, Or.inl h.2⟩, fundOnly, ⟨rfl, Or.inr rfl⟩, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- If čl. 90 is the rule for those who pay their own contribution, the conditions cross. -/
theorem conflict_if_own_contributions : GenuineConflict heavier (lighter .ownContributions) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩, no_common_fine witness rfl⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := employerOnly) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (not_moreSpecific_of (t := fundOnly) ⟨rfl, rfl, Or.inr rfl⟩ (fun h => Bool.noConfusion h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 88 tač. 3 kept to employers. -/
def heavierEmployers : Norm Case FineKM :=
  { heavier with scope := fun s => s.otherSanction = false ∧ s.employer = true ∧ s.obstructsInspection = true }

/-- The same where čl. 88 is also kept to employers: the witness is both. -/
theorem conflict_if_roles : GenuineConflict heavierEmployers (lighter .ownContributions) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩, no_common_fine witness rfl⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := employerOnly) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (not_moreSpecific_of (t := fundOnly) ⟨rfl, rfl, Or.inr rfl⟩ (fun h => Bool.noConfusion h.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: in particularly mitigating circumstances a fine of 500 KM honours both, on every reading. -/
theorem no_collision_if_mitigated (r : Reading) (s : Case) (h : s.mitigated = true) : ¬ Collide heavier (lighter r) s :=
  fun ⟨_, _, hc⟩ => hc 500 ⟨⟨by decide, Or.inr ⟨h, by decide⟩⟩, ⟨by decide, Or.inl (by decide)⟩⟩

/-! ## Were they two misdemeanours (Zakon o prekršajima čl. 14 st. 1) -/

/-- The fines fixed for each of two misdemeanours, before the single fine is imposed. -/
structure Fixings where
  under88 : FineKM
  under90 : FineKM

def heavierIfTwo : Norm Case Fixings :=
  { source := heavier.source, scope := heavier.scope, deontic := .duty fun s f => within 2000 5000 s f.under88 }

def lighterIfTwo (r : Reading) : Norm Case Fixings :=
  { source := (lighter r).source, scope := (lighter r).scope, deontic := .duty fun s f => within 500 1000 s f.under90 }

/-- On the reading not taken each range bounds its own fine and nothing collides. -/
theorem no_collision_if_two (r : Reading) (s : Case) : ¬ Collide heavierIfTwo (lighterIfTwo r) s :=
  fun ⟨_, _, hc⟩ => hc ⟨2000, 500⟩ ⟨⟨by decide, Or.inl (by decide)⟩, ⟨by decide, Or.inl (by decide)⟩⟩

end BihLaw.Findings.Bih0165
