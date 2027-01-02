import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2647: compensated cirrhosis without clinical signs, Child-Pugh A: 30-50 % (Lista invaliditeta 63/21, point 183 b) vs 60 % (point 183 c)

* b) 'Srednje oštećenje funkcije jetre Bilo koja jetrena bolest sa stepenom fibroze jetre METAVIR IV (ciroza bez kliničkih manifestacija ciroze), stanje
  nakon transplantacije jetre bez komplikacija, primarna biliarna ciroza ili primarni sklerozirajući holangitis bez komplikacija i bez kliničkih simptoma
  pruritusa. | 30-50%'
* c) 'Teško oštećenje funkcije jetre (Ciroza jetra kompenzovana Child-Pugh A ili MELD<12) | 60%'
* e) 80-90 %: the same compensated cirrhosis 'sa variksima jednjaka bilo kojeg gradusa' or 'sa znacima pojave encefalopatije, ascitesa, varicealnog
  krvarenja ili nakon prve klinički dokumentovane dekompenzacije'.
* f) 100 %: 'ciroza jetre, Child Pugh B ili C, odnosno MELD >=12, bez obzira na znakove dekompenzacije', and others.

Items e) and f) are exceptions of b) and c): they name the graver cases.

**Medical assumptions, not texts of the corpus**: a cirrhosis without clinical manifestations can be compensated and of class A (the witness); a
compensated cirrhosis of class A can have manifestations item e) does not name (an enlarged spleen, say). 'Kompenzovana' and the scores are findings
of the examining physician; the List does not define them.

The items compared as written cross: b) also covers a transplanted liver, c) also a cirrhosis with manifestations (`conflict`). Compared only on
cirrhosis, with f) read into b), the result turns on the second assumption: if it holds, b) is the narrower rule and prevails
(`settled_if_cirrhosis_alone`); if a class A cirrhosis outside e) never has manifestations, both items describe the same persons and the conflict is
genuine (`conflict_if_same_persons`). No words of the List decide.
-/

namespace BihLaw.Findings.Bih2647

/-- A person with a damaged liver. -/
structure Liver where
  /-- Fibrosis of degree METAVIR IV: cirrhosis. -/
  cirrhosis : Bool
  /-- 'Kliničke manifestacije ciroze'. -/
  manifestations : Bool
  /-- 'Kompenzovana'. -/
  compensated : Bool
  /-- Child-Pugh class A (otherwise, for a cirrhosis, B or C). -/
  childA : Bool
  meld : Nat
  /-- Varices of the oesophagus, encephalopathy, ascites, bleeding, or an earlier decompensation (item e). -/
  signsOfE : Bool
  /-- The other cases of item b): a transplanted liver without complications, primary biliary cirrhosis or primary sclerosing cholangitis
  without complications and pruritus. -/
  otherCaseOfB : Bool
  deriving Repr, DecidableEq

def src (a : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Lista invaliditeta"
    gazette := "Službene novine Federacije BiH 63/21", article := a }

/-- Item e) (quoted above): compensated cirrhosis, class A or MELD under 12, with its signs. -/
def itemE : Exception Liver :=
  { source := src "Prilog tač. 183 e)"
    holds := fun l => l.cirrhosis = true ∧ l.compensated = true ∧ (l.childA = true ∨ l.meld < 12) ∧ l.signsOfE = true }

/-- Item f) (quoted above), its part on cirrhosis: class B or C, or MELD of 12 and more. -/
def itemF : Exception Liver :=
  { source := src "Prilog tač. 183 f)"
    holds := fun l => l.cirrhosis = true ∧ (l.childA = false ∨ 12 ≤ l.meld) }

/-- Item b) (quoted above): METAVIR IV without clinical manifestations, or one of its other cases. -/
def itemB : Norm Liver Nat :=
  { source := src "Prilog tač. 183 b)"
    enacted := 20210910
    scope := fun l => (l.cirrhosis = true ∧ l.manifestations = false) ∨ l.otherCaseOfB = true
    exceptions := [itemE, itemF]
    deontic := .duty fun _ pct => 30 ≤ pct ∧ pct ≤ 50 }

/-- Item c) (quoted above): cirrhosis, compensated, class A or MELD under 12. -/
def itemC : Norm Liver Nat :=
  { source := src "Prilog tač. 183 c)"
    enacted := 20210910
    scope := fun l => l.cirrhosis = true ∧ l.compensated = true ∧ (l.childA = true ∨ l.meld < 12)
    exceptions := [itemE, itemF]
    deontic := .duty fun _ pct => pct = 60 }

/-- Cirrhosis found by biopsy, no manifestations, compensated, class A, MELD 8, nothing of item e). -/
def witness : Liver :=
  { cirrhosis := true, manifestations := false, compensated := true, childA := true, meld := 8, signsOfE := false, otherCaseOfB := false }

theorem no_exception : ∀ e ∈ [itemE, itemF], ¬ e.holds witness := by
  intro e he h
  simp only [List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl
  · exact Bool.noConfusion h.2.2.2
  · rcases h.2 with h | h
    · exact Bool.noConfusion h
    · exact absurd h (by decide : ¬ 12 ≤ (8 : Nat))

/-- The witness is a METAVIR IV cirrhosis without clinical manifestations, so 30 to 50 % by b); and a compensated cirrhosis of class A, so 60 % by c).
Nothing of e) or f) is met. -/
theorem conflict : GenuineConflict itemB itemC :=
  ⟨witness,
   ⟨⟨Or.inl ⟨rfl, rfl⟩, no_exception⟩, ⟨⟨rfl, rfl, Or.inl rfl⟩, no_exception⟩,
    fun c (h : (30 ≤ c ∧ c ≤ 50) ∧ c = 60) => by omega⟩,
   unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with cirrhosis := false, otherCaseOfB := true })
      (Or.inr rfl) (fun h => Bool.noConfusion h.1))
    (not_moreSpecific_of (t := { witness with manifestations := true })
      ⟨rfl, rfl, Or.inl rfl⟩ (fun h => h.elim (fun h => Bool.noConfusion h.2) (fun h => Bool.noConfusion h)))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Item b) on another reading: its part on cirrhosis alone, without the cases of f), a cirrhosis without manifestations being compensated. -/
def cirrhosisOfB : Norm Liver Nat :=
  { itemB with
    scope := fun l => l.cirrhosis = true ∧ l.manifestations = false ∧ l.compensated = true ∧ l.childA = true ∧ l.meld < 12 }

/-- Control: then b) is the narrower rule and prevails (30 to 50 %); c) keeps the cirrhosis with manifestations. -/
theorem settled_if_cirrhosis_alone : Settled cirrhosisOfB itemC :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.2.1, Or.inl h.2.2.2.1⟩,
     { witness with manifestations := true }, ⟨rfl, rfl, Or.inl rfl⟩, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Item c) where a compensated cirrhosis of class A outside item e) never has manifestations, without the cases of f). -/
def cWithoutManifestations : Norm Liver Nat := { itemC with scope := cirrhosisOfB.scope }

/-- Control: then the two describe the same persons, and the conflict is genuine also when only cirrhosis is compared. -/
theorem conflict_if_same_persons : GenuineConflict cirrhosisOfB cWithoutManifestations :=
  ⟨witness,
   ⟨⟨⟨rfl, rfl, rfl, rfl, (by decide : (8 : Nat) < 12)⟩, no_exception⟩,
    ⟨⟨rfl, rfl, rfl, rfl, (by decide : (8 : Nat) < 12)⟩, no_exception⟩,
    fun c (h : (30 ≤ c ∧ c ≤ 50) ∧ c = 60) => by omega⟩,
   unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2647
