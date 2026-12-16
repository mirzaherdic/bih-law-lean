import Logic.Schemes.Definitions

/-!
# BihLaw.DefinitionsDemo

**Fictional** controls for the proposed proof shape of a circle of definitions (MH-349,
`docs/lexifina.md` "Definition circles"). Nothing here cites a real act or is a finding.

The shape is Lexifina's (`Logic.Kernel.Law`, vendored): a set of definitions is a `Logic.Defs Term
(Thing → Bool)`, each term's meaning given the meanings of all terms; `Logic.Paradox` says no
assignment of meanings satisfies them, `Logic.Circular` that two do and differ, and
`Logic.Defs.Determined` that any two that satisfy them agree. A cycle in the definition graph
(`scripts/corpus/definitions.py`) is one of three things, and each has its own theorem shape:

* **No meaning** (`paradox`): a DEMO law defines an *authority* as a listed body or a *sector
  body*, and a *sector body* as a body in a utility sector that is *not an authority*. For a
  utility body that is not listed, being a sector body would mean not being one.
* **The repaired reading** (`repaired_determined`): the same two definitions with "not an
  authority" read as "not a listed body" (the narrower definition of the same law). No circle is
  left, and the meanings are fixed: the theorem is `Determined`, the negative control.
* **Several meanings** (`supervision_circular`): a DEMO law defines a *public body* as a body
  financed from public funds, or one supervised by a public body. Where two unfinanced bodies
  supervise each other, "both public" and "neither public" both satisfy the definition: the circle
  leaves their status open unless the definition is read inductively (the least meaning), which is
  the usual reading and harmless where supervision runs in no circle in fact.

A BiH instance would quote both definitions in `Source`s and state each theorem for the reading it
rests on, as the conflict findings do; it stays a candidate (`definition_defect`, `docs/method.md`)
until that kind has a proof predicate and a cross-check contract.
-/

namespace BihLaw.DefinitionsDemo

open Logic

/-- Two terms of the DEMO law. -/
inductive Term where
  | authority | sectorBody
  deriving DecidableEq, Repr

/-- A body: listed in the DEMO law's list of authorities or not; in a utility sector or not. -/
structure Body where
  listed : Bool
  utility : Bool
  deriving DecidableEq, Repr

/-- As written: an authority is a listed body or a sector body; a sector body is a utility body
that is not an authority. -/
def asWritten : Defs Term (Body → Bool) where
  meaning
    | .authority, m => fun b => b.listed || m .sectorBody b
    | .sectorBody, m => fun b => b.utility && !m .authority b

/-- A utility body that is not listed: no meaning of the two terms satisfies the definitions. -/
def paradox : Paradox asWritten where
  none_satisfies := by
    intro m hm
    have h₁ := congrFun (hm .authority) ⟨false, true⟩
    have h₂ := congrFun (hm .sectorBody) ⟨false, true⟩
    simp only [asWritten, Bool.false_or, Bool.true_and] at h₁ h₂
    rw [h₁] at h₂
    cases hs : m .sectorBody ⟨false, true⟩ <;> simp [hs] at h₂

theorem asWritten_unsatisfiable : ¬ asWritten.Satisfiable := paradox.unsatisfiable

/-- Repaired reading: "not an authority" in the sector-body definition read as "not listed". -/
def repaired : Defs Term (Body → Bool) where
  meaning
    | .authority, m => fun b => b.listed || m .sectorBody b
    | .sectorBody, _ => fun b => b.utility && !b.listed

/-- Negative control: without the circle the definitions fix both meanings. -/
theorem repaired_determined : repaired.Determined := by
  intro m₁ m₂ h₁ h₂ t
  have s₁ := h₁ .sectorBody
  have s₂ := h₂ .sectorBody
  simp only [repaired] at s₁ s₂
  cases t with
  | sectorBody => rw [s₁, s₂]
  | authority =>
    rw [h₁ .authority, h₂ .authority]
    simp only [repaired, s₁, s₂]

/-- The repaired reading is satisfiable: the meanings it fixes, written out. -/
theorem repaired_satisfiable : repaired.Satisfiable :=
  ⟨fun t => match t with
    | .authority => fun b => b.listed || (b.utility && !b.listed)
    | .sectorBody => fun b => b.utility && !b.listed,
   by intro t; cases t <;> rfl⟩

/-- Two DEMO bodies; each supervises the other. -/
abbrev Entity := Bool

/-- A public body is one financed from public funds or supervised by a public body; neither DEMO
body is financed, and each is supervised by the other. -/
def supervision (financed : Entity → Bool) : Defs Unit (Entity → Bool) where
  meaning _ m := fun e => financed e || m () (!e)

/-- With no body financed, "neither is public" and "both are public" both satisfy the definition. -/
def supervision_circular : Circular (supervision (fun _ => false)) where
  first := fun _ _ => false
  second := fun _ _ => true
  first_ok := by intro t; rfl
  second_ok := by intro t; rfl
  term := ()
  differ := by
    intro h
    have := congrFun h true
    simp at this

theorem supervision_undetermined : ¬ (supervision (fun _ => false)).Determined :=
  supervision_circular.undetermined

/-- Once a body is financed, the circle closes on it: every satisfying meaning makes both public. -/
theorem supervision_financed_determined :
    (supervision (fun e => e)).Determined := by
  intro m₁ m₂ h₁ h₂ t
  cases t
  have a₁ := congrFun (h₁ ()) true
  have b₁ := congrFun (h₁ ()) false
  have a₂ := congrFun (h₂ ()) true
  have b₂ := congrFun (h₂ ()) false
  simp only [supervision, Bool.true_or, Bool.false_or, Bool.not_true, Bool.not_false] at a₁ b₁ a₂ b₂
  funext e
  cases e
  · rw [b₁, b₂, a₁, a₂]
  · rw [a₁, a₂]

end BihLaw.DefinitionsDemo
