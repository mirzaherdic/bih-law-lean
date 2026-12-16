import Logic.Kernel.Law

/-!
# Logic.Schemes.Definitions: two definitions that lean on each other

Circular definitions in the corpus take three shapes, each a pair of terms over the same things:

* **mutual restriction**: `A` means a `B` with property `p`, and `B` means an `A` with property `q` ("minority"
  includes groups "underrepresented in science and engineering", and that means a "minority group" meeting a
  statistical test). Both "nothing is an `A` or a `B`" and "`A` and `B` are exactly the things with `p` and `q`"
  satisfy the two definitions, so wherever something has both properties its status is left open.
* **mutual exclusion**: `A` means a thing with `p` that is not a `B`, and `B` means a thing with `q` that is not an
  `A` ("excludes persons covered under paragraph (a)(2)" and "excludes persons covered under paragraph (a)(1)"). A
  thing with both properties can be an `A` and not a `B`, or a `B` and not an `A`: the definitions do not say which.
* **self-reference**: `A` means an `A` with property `p` (a term defined by itself): any part of `p` will do.

Each theorem builds the `Circular` witness from one thing for which the definitions leave the answer open. The
contrast is `defs_determined_of_rank` (Resolution.lean): definitions without a circle always fix their meanings.
-/

namespace Logic.Definitions

/-- Two terms defined together. -/
inductive Two where
  | first | second
  deriving DecidableEq, Repr

variable {Thing : Type}

/-- Mutual restriction: the first term means a second-term thing with `p`, the second a first-term thing with `q`. -/
def restriction (p q : Thing → Bool) : Defs Two (Thing → Bool) where
  meaning
    | .first, m => fun x => m .second x && p x
    | .second, m => fun x => m .first x && q x

/-- Mutual restriction leaves open the status of any thing with both properties. -/
def restriction_circular (p q : Thing → Bool) (x : Thing) (hp : p x = true) (hq : q x = true) :
    Circular (restriction p q) where
  first := fun _ _ => false
  second := fun _ y => p y && q y
  first_ok := by intro t; cases t <;> rfl
  second_ok := by
    intro t; cases t <;> funext y <;> simp only [restriction] <;> cases p y <;> cases q y <;> rfl
  term := .first
  differ := by
    intro h
    have := congrFun h x
    simp [hp, hq] at this

/-- Mutual exclusion: the first term means a thing with `p` that is not of the second term, and the second a thing
with `q` that is not of the first. -/
def exclusion (p q : Thing → Bool) : Defs Two (Thing → Bool) where
  meaning
    | .first, m => fun x => p x && !m .second x
    | .second, m => fun x => q x && !m .first x

/-- Mutual exclusion leaves open, for any thing with both properties, which of the two terms it falls under. -/
def exclusion_circular (p q : Thing → Bool) (x : Thing) (hp : p x = true) (hq : q x = true) :
    Circular (exclusion p q) where
  first := fun t y => match t with | .first => p y | .second => q y && !p y
  second := fun t y => match t with | .first => p y && !q y | .second => q y
  first_ok := by
    intro t; cases t <;> funext y <;> simp only [exclusion] <;> cases p y <;> cases q y <;> rfl
  second_ok := by
    intro t; cases t <;> funext y <;> simp only [exclusion] <;> cases p y <;> cases q y <;> rfl
  term := .first
  differ := by
    intro h
    have := congrFun h x
    simp [hp, hq] at this

/-- Mutual inclusion: the first term means the things listed (`listed`) and any thing of the second term; the second
term means a thing of the first with property `q`. -/
def inclusion (listed q : Thing → Bool) : Defs Two (Thing → Bool) where
  meaning
    | .first, m => fun x => listed x || m .second x
    | .second, m => fun x => m .first x && q x

/-- Mutual inclusion leaves open the status of any thing not listed that has `q`: it can be counted under both terms or
under neither. -/
def inclusion_circular (listed q : Thing → Bool) (x : Thing) (hl : listed x = false) (hq : q x = true) :
    Circular (inclusion listed q) where
  first := fun t y => match t with | .first => listed y | .second => listed y && q y
  second := fun t y => match t with | .first => listed y || q y | .second => (listed y || q y) && q y
  first_ok := by
    intro t; cases t <;> funext y <;> simp only [inclusion] <;> cases listed y <;> cases q y <;> rfl
  second_ok := by
    intro t; cases t <;> funext y <;> simp only [inclusion] <;> cases listed y <;> cases q y <;> rfl
  term := .first
  differ := by
    intro h
    have := congrFun h x
    simp [hl, hq] at this

/-- Exclusion through a restriction: the first term means a thing of the second term with `p`; the second term means a
thing with `q` that is not of the first ("military design motor vehicle" means a "motor vehicle" designed to military
specifications; "motor vehicle" excludes military design motor vehicles). -/
def excludingRestriction (p q : Thing → Bool) : Defs Two (Thing → Bool) where
  meaning
    | .first, m => fun x => m .second x && p x
    | .second, m => fun x => q x && !m .first x

/-- For a thing with both properties the first term would have to mean itself and its own denial: no meaning
satisfies the definitions. -/
def excludingRestriction_paradox (p q : Thing → Bool) (x : Thing) (hp : p x = true) (hq : q x = true) :
    Paradox (excludingRestriction p q) where
  none_satisfies := by
    intro m hm
    have h₁ := congrFun (hm .first) x
    have h₂ := congrFun (hm .second) x
    simp only [excludingRestriction, hp, hq, Bool.and_true, Bool.true_and] at h₁ h₂
    rw [h₂] at h₁
    cases hm1 : m .first x <;> simp [hm1] at h₁

/-- Self-denial: one term, meaning a thing with `p` that is not of that term. -/
def selfDenial (p : Thing → Bool) : Defs Unit (Thing → Bool) where
  meaning _ m := fun x => p x && !m () x

/-- A term defined as excluding itself admits no meaning, wherever `p` holds. -/
def selfDenial_paradox (p : Thing → Bool) (x : Thing) (hp : p x = true) : Paradox (selfDenial p) where
  none_satisfies := by
    intro m hm
    have h := congrFun (hm ()) x
    simp only [selfDenial, hp, Bool.true_and] at h
    cases hm1 : m () x <;> simp [hm1] at h

/-- Self-reference: one term, meaning a thing of that term with property `p`. -/
def self (p : Thing → Bool) : Defs Unit (Thing → Bool) where
  meaning _ m := fun x => m () x && p x

/-- A term defined by itself leaves open the status of every thing with `p`. -/
def self_circular (p : Thing → Bool) (x : Thing) (hp : p x = true) : Circular (self p) where
  first := fun _ _ => false
  second := fun _ y => p y
  first_ok := by intro t; rfl
  second_ok := by intro t; funext y; simp only [self]; cases p y <;> rfl
  term := ()
  differ := by
    intro h
    have := congrFun h x
    simp [hp] at this

end Logic.Definitions
