import BihLaw.Defeasible

/-!
# BIH-3127, second formalization (MH-2390)

Written from the claim and the articles alone. A foreign or stateless child under 18, fully adopted by one citizen of
Republika Srpska and one of the Federation. RS čl. 10 st. 2 and 3 go by the adopters' agreement or by who reported the
child; BiH čl. 28 st. 2 by the entity of birth, and for a child born abroad without an agreement by the entity of residence.
-/

namespace BihLaw.Findings.Bih3127CrossCheck

/-- An entity's citizenship; also the conduct: the one entity citizenship the child is registered with (BiH čl. 28 st. 2
gives that of one entity; čl. 29 and RS čl. 29 st. 3 replace the one by the other). -/
inductive Entity where
  | rs
  | fbih
  deriving Repr, DecidableEq

inductive Place where
  | rs
  | fbih
  | brcko
  | abroad
  deriving Repr, DecidableEq

inductive ChildCitizenship where
  | foreign
  | stateless
  | bih
  deriving Repr, DecidableEq

structure Situation where
  adopter1 : Option Entity
  adopter2 : Option Entity
  /-- "potpuno usvojio" / "u potpunosti usvojio". -/
  fullAdoption : Bool
  adoptedUnderConstitution : Bool
  age : Nat
  /-- Before the adoption. -/
  citizenship : ChildCitizenship
  birthplace : Place
  /-- `.abroad`: no residence in BiH. -/
  residence : Place
  /-- The entity citizenship both adopters agree on, if any. -/
  agreed : Option Entity
  /-- The adopter who reported the child, or applied for its entry. -/
  reportedBy : Option Entity
  deriving Repr, DecidableEq

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14", article := article }

def bihSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article := article }

def DifferentEntities (s : Situation) : Prop :=
  (s.adopter1 = some .rs ∧ s.adopter2 = some .fbih) ∨ (s.adopter1 = some .fbih ∧ s.adopter2 = some .rs)

/-- The child of RS čl. 10 st. 1, which st. 2 and 3 go on to speak of ("dijete"): "Dijete mlađe od 18 godina koje ima strano
državljanstvo ili je bez državljanstva i koje je potpuno usvojio …". Čl. 41 applies čl. 10 from the entry into force of the
Constitution. -/
def RsChild (s : Situation) : Prop :=
  DifferentEntities s ∧ s.fullAdoption = true ∧ s.adoptedUnderConstitution = true ∧ s.age < 18 ∧ s.citizenship ≠ .bih

/-- RS čl. 10 st. 2: "Ako je jedan od usvojilaca državljanin Republike Srpske, a drugi je državljanin Federacije Bosne i
Hercegovine, dijete stiče državljanstvo Republike Srpske ako su oba usvojioca saglasna." No word on the place of birth. -/
def agreement : Norm Situation Entity :=
  { source := rsSource "čl. 10 st. 2"
    scope := fun s => RsChild s ∧ s.agreed = some .rs
    deontic := .duty fun _ c => c = .rs }

/-- RS čl. 10 st. 3: "Ukoliko oba usvojioca nisu saglasni da dijete stekne državljanstvo Republike Srpske, a dijete je rođeno
ili ima prebivalište na teritoriji Republike Srpske, ili, ukoliko dijete nema prebivalište na teritoriji Republike Srpske,
dijete stiče državljanstvo Republike Srpske ako je usvojilac koji je prijavio dijete državljanin Republike Srpske."
The sentence can be read so that a child born or resident in RS needs no report. The report is asked of every child here,
the narrower reading; the witnesses below were neither born nor resident in RS and meet both. -/
def rsReport : Norm Situation Entity :=
  { source := rsSource "čl. 10 st. 3"
    scope := fun s => RsChild s ∧ s.agreed ≠ some .rs ∧ s.reportedBy = some .rs
    deontic := .duty fun _ c => c = .rs }

/-- `c` is the citizenship of the entity named, if one is named. -/
def Follows (e : Option Entity) (c : Entity) : Prop := ∀ x, e = some x → c = x

def Place.entity : Place → Option Entity
  | .rs => some .rs
  | .fbih => some .fbih
  | _ => none

/-- BiH čl. 28 st. 2, for "potpuno usvajanje": "Ako roditelji ili usvojitelji imaju državljanstva različitih entiteta, dijete
će: a) steći državljanstvo entiteta u kojem je rođeno, i b) ako je rođeno u inostranstvu, dijete će: 1) steći
državljanstvo entiteta kako je to dogovoreno među roditeljima, ili 2) ako dogovor nije postignut, … državljanstvo entiteta
u kojem ima prebivalište u Bosni i Hercegovini, ili ako mjesto prebivališta ne postoji, državljanstvo entiteta roditelja
koji je podnio molbu za upisivanje djeteta." The agreement counts only for a child born abroad. For birth or residence in
Brčko the paragraph names no entity. The child acquires the citizenship of BiH under čl. 8 ("mlađe od 18 godina", "u
potpunosti usvojio", "nakon stupanja na snagu Ustava"), so it did not have it before. -/
def entityOf : Norm Situation Entity :=
  { source := bihSource "čl. 28 st. 2 tač. a; čl. 28 st. 2 tač. b"
    scope := fun s => DifferentEntities s ∧ s.fullAdoption = true ∧ s.adoptedUnderConstitution = true ∧ s.age < 18 ∧
      s.citizenship ≠ .bih
    deontic := .duty fun s c =>
      match s.birthplace with
      | .abroad =>
        match s.agreed with
        | some e => c = e
        | none =>
          match s.residence with
          | .abroad => Follows s.reportedBy c
          | p => Follows p.entity c
      | p => Follows p.entity c }

/-- A foreign child of five, born in the Federation, adopted by a citizen of RS and one of the Federation, who agree on the
citizenship of RS. -/
def witness : Situation :=
  { adopter1 := some .rs, adopter2 := some .fbih, fullAdoption := true, adoptedUnderConstitution := true, age := 5
    citizenship := .foreign, birthplace := .fbih, residence := .fbih, agreed := some .rs, reportedBy := some .rs }

/-- The same child, the adopters not agreed, reported by the adopter who is a citizen of RS. -/
def witnessReport : Situation := { witness with agreed := none }

/-- The same, the child born abroad and living in the Federation. -/
def witnessResidence : Situation := { witnessReport with birthplace := .abroad }

/-- The witness: RS čl. 10 st. 2 gives the citizenship of RS because both adopters agree; BiH čl. 28 st. 2 tač. a gives that
of the Federation, where the child was born, and leaves nothing to an agreement. -/
theorem conflict : GenuineConflict agreement entityOf := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩,
    unsettled_of_order_ne (by simp [agreement, entityOf, rsSource, bihSource]) (fun h => h) (fun h => h)⟩
  · simp [agreement, RsChild, DifferentEntities, witness]
  · simp [entityOf, DifferentEntities, witness]
  · rintro c ⟨h1, h2⟩
    simp [witness, Follows, Place.entity] at h1 h2
    rw [h1] at h2; cases h2

theorem unsettled_report : ¬ Settled rsReport entityOf ∧ ¬ Settled entityOf rsReport :=
  unsettled_of_order_ne (by simp [rsReport, entityOf, rsSource, bihSource]) (fun h => h) (fun h => h)

/-- Čl. 10 st. 3 against tač. a: the RS adopter's report against birth in the Federation. -/
theorem conflict_report : GenuineConflict rsReport entityOf := by
  refine ⟨witnessReport, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩, unsettled_report⟩
  · simp [rsReport, RsChild, DifferentEntities, witnessReport, witness]
  · simp [entityOf, DifferentEntities, witnessReport, witness]
  · rintro c ⟨h1, h2⟩
    simp [witnessReport, witness, Follows, Place.entity] at h1 h2
    rw [h1] at h2; cases h2

/-- Čl. 10 st. 3 against tač. b: the RS adopter's report against residence in the Federation. -/
theorem conflict_residence : GenuineConflict rsReport entityOf := by
  refine ⟨witnessResidence, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩,
    unsettled_report⟩
  · simp [rsReport, RsChild, DifferentEntities, witnessResidence, witnessReport, witness]
  · simp [entityOf, DifferentEntities, witnessResidence, witnessReport, witness]
  · rintro c ⟨h1, h2⟩
    simp [witnessResidence, witnessReport, witness, Follows, Place.entity] at h1 h2
    rw [h1] at h2; cases h2

/-- Control: for a child born abroad an agreement leads to the same result under both laws. -/
theorem no_collision_agreed_abroad (s : Situation) (hb : s.birthplace = .abroad) : ¬ Collide agreement entityOf s := by
  rintro ⟨⟨⟨_, ha⟩, _⟩, _, hc⟩
  refine hc .rs ⟨rfl, ?_⟩
  simp [hb, ha]

end BihLaw.Findings.Bih3127CrossCheck
