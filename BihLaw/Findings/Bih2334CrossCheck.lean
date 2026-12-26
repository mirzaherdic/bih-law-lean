import BihLaw.Defeasible

/-!
# BIH-2334, cross-check (MH-2158)

Second formalization, written from the claim and the articles in `corpus/` only.

A child born abroad of a citizen of the Federation and a citizen of Republika Srpska who do not agree on its entity
citizenship. The state law lets the parent decide who had the child entered in the register of births at the diplomatic or
consular mission (čl. 28 st. 2 tač. b). The law of the Federation lets the parent decide who applied for the entry to the
competent authority in the Federation (čl. 5 st. 1 tač. e). When one parent did the first and the other the second, the
laws name different entities.

`no_conflict_if_both_allowed`: the collision rests on one entity citizenship at a time (state čl. 25).
`agree_if_same_parent`: nothing collides where one and the same parent took both steps.
-/

namespace BihLaw.Findings.Bih2334CrossCheck

inductive Entity where
  | federation
  | rs
  deriving DecidableEq

inductive Parent where
  | mother
  | father
  deriving DecidableEq

structure Situation where
  /-- 'rođeno nakon stupanja na snagu Ustava Bosne i Hercegovine'. -/
  bornAfterConstitution : Bool
  bornAbroad : Bool
  /-- Entity citizenship of each parent when the child is born (`none`: no citizen of BiH). -/
  atBirth : Parent → Option Entity
  /-- Entity citizenship of each parent when the child is entered or the application is made. -/
  atEntry : Parent → Option Entity
  /-- The entity whose citizenship the parents agreed on, if they did. -/
  agreed : Option Entity
  /-- The parent who had the child entered at the diplomatic or consular mission of BiH, if one did. -/
  enteredAtMission : Option Parent
  /-- The parent who applied for the entry to the competent authority in the Federation, if one did. -/
  appliedInFederation : Option Parent

/-- Which entity citizenships the child is entered with. -/
structure Conduct where
  has : Entity → Bool

/-- One parent a citizen of the Federation and the other of Republika Srpska when the child is born. -/
def oneOfEach (s : Situation) : Prop :=
  (s.atBirth .mother = some .federation ∧ s.atBirth .father = some .rs) ∨
    (s.atBirth .mother = some .rs ∧ s.atBirth .father = some .federation)

/-- FBiH čl. 5 st. 1 tač. e): 'ako je dijete rođeno u inozemstvu, a u vrijeme rođenja djeteta jedan od roditelja je bio
državljanin Federacije, a drugi roditelj državljanin Republike Srpske, pod uvjetom: - da su roditelji saglasni s tim da dijete ima
državljanstvo Federacije ili - ako nisu saglasni, da je roditelj koji je podnio prijavu za upis djeteta u matičnu knjigu rođenih
nadležnom organu u Federaciji u to vrijeme imao državljanstvo Federacije'. The opening words of st. 1 add the birth after
the Constitution. By čl. 30 st. 3 a person living abroad may apply through the mission 'ili neposredno nadležnoj matičnoj službi',
so the application needs no step at the mission. Čl. 1 ('u skladu sa') is no clause giving way to the state law. -/
def applicantInFederation : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .fbih
        rank := .law
        act := "Zakon o državljanstvu Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 34/16"
        article := "čl. 5 st. 1 tač. e" }
    enacted := 20160505
    scope := fun s =>
      s.bornAfterConstitution = true ∧ s.bornAbroad = true ∧ oneOfEach s ∧
        (s.agreed = some .federation ∨
          (s.agreed = none ∧ ∃ p, s.appliedInFederation = some p ∧ s.atEntry p = some .federation))
    deontic := .duty fun _ c => c.has .federation = true }

/-- State čl. 28 st. 2 tač. b) 2), first dash: 'Ako roditelji ili usvojitelji imaju državljanstva različitih entiteta, dijete će: … b)
ako je rođeno u inostranstvu, dijete će: … 2) ako dogovor nije postignut, dijete će steći: - u slučaju sticanja porijeklom,
državljanstvo entiteta roditelja koji je u diplomatsko-konzularnom predstavništvu Bosne i Hercegovine upisao dijete u matičnu
knjigu rođenih'. Both parents are citizens of BiH, so the child born after the Constitution acquires by descent (čl. 6 tač. a).
With `oneEntity`, čl. 25: such persons 'već imaju državljanstvo jednog od entiteta', one and not both. Entity laws on citizenship
must agree with this law (čl. 1 st. 2). -/
def entrantAtMission (oneEntity : Prop) : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .state
        rank := .law
        act := "Zakon o državljanstvu Bosne i Hercegovine"
        gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
        article := "čl. 28 st. 2 tač. b, čl. 25" }
    scope := fun s =>
      s.bornAfterConstitution = true ∧ s.bornAbroad = true ∧ oneOfEach s ∧ s.agreed = none ∧
        ∃ p e, s.enteredAtMission = some p ∧ s.atEntry p = some e
    deontic := .duty fun s c =>
      (∀ p e, s.enteredAtMission = some p → s.atEntry p = some e → c.has e = true) ∧
        (oneEntity → ¬ (c.has .federation = true ∧ c.has .rs = true)) }

/-- The mother is a citizen of the Federation, the father of Republika Srpska. -/
def citizenship : Parent → Option Entity
  | .mother => some .federation
  | .father => some .rs

/-- Born abroad, no agreement; the father had the child entered at the mission, the mother applied to a registrar in the
Federation. -/
def witness : Situation :=
  { bornAfterConstitution := true
    bornAbroad := true
    atBirth := citizenship
    atEntry := citizenship
    agreed := none
    enteredAtMission := some .father
    appliedInFederation := some .mother }

/-- The parents of the child do not agree. The father, a citizen of Republika Srpska, had it entered at the mission: by the
state law it is a citizen of Republika Srpska, and of one entity only. The mother, a citizen of the Federation, applied to
the registrar in the Federation: by the law of the Federation it is a citizen of the Federation. Neither article asks who was
first, or that the other parent took no step. Two legal orders, neither yields. -/
theorem conflict : GenuineConflict applicantInFederation (entrantAtMission True) := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩, ?_⟩
  · exact ⟨rfl, rfl, Or.inl ⟨rfl, rfl⟩, Or.inr ⟨rfl, .mother, rfl, rfl⟩⟩
  · intro e he; cases he
  · exact ⟨rfl, rfl, Or.inl ⟨rfl, rfl⟩, rfl, .father, .rs, rfl, rfl⟩
  · intro e he; cases he
  · intro c h
    exact h.2.2 trivial ⟨h.1, h.2.1 .father .rs rfl rfl⟩
  · exact unsettled_of_order_ne (by simp [applicantInFederation, entrantAtMission]) (fun h => h) (fun h => h)

/-- Control: if a child could hold the citizenship of both entities, entering both would honour both laws. -/
theorem no_conflict_if_both_allowed : ¬ GenuineConflict applicantInFederation (entrantAtMission False) := by
  rintro ⟨s, hg⟩
  exact hg.1.2.2 ⟨fun _ => true⟩ ⟨rfl, fun _ _ _ _ => rfl, fun h => h.elim⟩

/-- Control: where one parent took both steps, the laws name the same entity and nothing collides. -/
theorem agree_if_same_parent (s : Situation) (h : s.enteredAtMission = s.appliedInFederation) :
    ¬ Collide applicantInFederation (entrantAtMission True) s := by
  rintro ⟨⟨⟨_, _, _, hf⟩, _⟩, ⟨⟨_, _, _, hn, _⟩, _⟩, hc⟩
  rcases hf with hf | ⟨_, p, hp, he⟩
  · rw [hn] at hf; cases hf
  · refine hc ⟨fun e => decide (e = .federation)⟩ ⟨rfl, ?_, ?_⟩
    · intro q e hq hqe
      rw [h, hp] at hq
      cases hq
      rw [he] at hqe
      cases hqe
      rfl
    · intro _ hb
      exact absurd hb.2 (by decide)

end BihLaw.Findings.Bih2334CrossCheck
