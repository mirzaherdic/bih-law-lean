import BihLaw.Defeasible

/-!
# BIH-2958, blind cross-check (MH-2739)

Independent second formalization, from the claim and the corpus text only. The public order law of the Hercegovačko-neretvanski kanton fines whoever
quarrels in public 100 KM, a fixed sum, and the parent of a minor who does so for want of care 500 to 1.000 KM. The misdemeanour law of the Federation
punishes the parent of a child under 14 for the child's misdemeanour as if the parent had committed it (čl. 40 st. 7), so with 100 KM.
-/

namespace BihLaw.Findings.Bih2958CrossCheck

/-- HNK Zakon o javnom redu i miru, at the article given. -/
def zjrm (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o javnom redu i miru"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 9/09", article }

/-- FBiH Zakon o prekršajima, at the article given. -/
def zop (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- Fines are counted in fening. -/
def km (n : Nat) : Nat := n * 100

/-- A range of fines, both ends included. -/
structure Range where
  lo : Nat
  hi : Nat

/-- The fine `c` lies in `r`. Čl. 19 of the FBiH law: where no graver consequences followed and there are mitigating circumstances, the court may go
below the least fine laid down, 'ali ne ispod najmanje zakonske mjere te vrste kazne', for a natural person 30,00 KM (čl. 22 st. 4). It never lifts
the upper end. -/
def Range.Admits (r : Range) (mitigated : Bool) (c : Nat) : Prop :=
  (if mitigated then km 30 else r.lo) ≤ c ∧ c ≤ r.hi

/-- Who answers for the child. -/
inductive Guardian where
  | parent
  | adoptiveParent
  | guardian
  deriving DecidableEq

/-- What the child did. -/
inductive ChildAct where
  /-- čl. 5 st. 1 tač. a: 'svađom, vikom, nepristojnim ili drskim ponašanjem' in a public place -/
  | quarrel
  /-- čl. 5 st. 3 tač. a: 'naročito drskim ponašanjem' in a public place -/
  | veryInsolent
  /-- čl. 5 st. 4 tač. a: 'izazivanjem, učestvovanjem ili pomaganjem u tuči, zlostavljanjem ili fizičkim napadom' in a public place -/
  | fight
  /-- a misdemeanour of another regulation -/
  | otherRegulation
  deriving DecidableEq

/-- A misdemeanour of a minor in the canton, and the adult who answers for the minor. -/
structure Situation where
  adult : Guardian
  /-- completed years at the time of the act -/
  age : Nat
  act : ChildAct
  /-- the act follows from a failure of the due care ('skrb', 'staranje') -/
  careNeglected : Bool
  /-- the act follows from a failure of the due supervision ('nadzor') -/
  supervisionNeglected : Bool
  /-- the adult was able to exercise it -/
  able : Bool
  /-- čl. 19 of the FBiH law: no graver consequences, and mitigating circumstances -/
  mitigated : Bool

/-- Čl. 5: st. 1 'Novčanom kaznom od 100,00 KM', one sum (čl. 22 st. 1 of the FBiH law allows a fixed amount; the other paragraphs of čl. 5 write
'od … - …'); st. 3, 400 to 700 KM; st. 4, 500 to 1.000 KM. Ranges of other regulations are not modelled. -/
def rangeOfAct : ChildAct → Option Range
  | .quarrel => some ⟨km 100, km 100⟩
  | .veryInsolent => some ⟨km 400, km 700⟩
  | .fight => some ⟨km 500, km 1000⟩
  | .otherRegulation => none

/-- Čl. 5 st. 4 tač. k: 'roditelj ili staratelj maloljetnika ili štićenika koji je učinio prekršaj protiv javnog reda i mira propisan ovim Zakonom, ako
je izvršenje prekršaja posljedica njihovog propuštanja dužnog staranja o maloljetniku ili štićeniku, a u mogućnosti su da takav nadzor obavljaju': 500
to 1.000 KM. Adoptive parents are not named; they are left out here. 'Maloljetnik' has no lower age: where the law means 14 to 18 it says so (čl. 2 st. 3
and 4). -/
def canton : Norm Situation Nat where
  source := zjrm "čl. 5 st. 4 tač. k"
  enacted := 20100108
  scope s := s.adult ≠ .adoptiveParent ∧ s.age < 18 ∧ s.act ≠ .otherRegulation ∧ s.careNeglected = true ∧ s.able = true
  deontic := .duty fun s c => (Range.mk (km 500) (km 1000)).Admits s.mitigated c

/-- Čl. 40 st. 7: 'Kada je maloljetnik koji nije navršio 14 godina počinio prekršaj zbog propuštanja dužnog nadzora roditelja, usvojitelja, odnosno
staratelja, a ove osobe su bile u mogućnosti da takav nadzor vrše, roditelj, usvojitelj ili staratelj maloljetnika bit će kažnjen za prekršaj kao da ga
je sam učinio.' The fine is the one laid down for the child's own misdemeanour (here čl. 5 of the cantonal law). The paragraph itself speaks of a misdemeanour of a child
under 14, though none can be tried (st. 2).

`overrides`: čl. 113 st. 2, 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.' It names the
law to apply; across legal orders it does not make the cantonal rule lawful, so it does not settle the pair. -/
def federation : Norm Situation Nat where
  source := zop "čl. 40 st. 7, čl. 113 st. 2"
  enacted := 20140814
  scope s := s.age < 14 ∧ s.supervisionNeglected = true ∧ s.able = true
  overrides src := src.rank = .law
  deontic := .duty fun s c => ∀ r, rangeOfAct s.act = some r → r.Admits s.mitigated c

/-- A girl of twelve shouts and quarrels in a street because her father, who could have watched her, did not. -/
def witness (mitigated : Bool) : Situation :=
  { adult := .parent, age := 12, act := .quarrel, careNeglected := true, supervisionNeglected := true, able := true, mitigated }

theorem unsettled : ¬ Settled canton federation ∧ ¬ Settled federation canton :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

theorem both_apply (m : Bool) : canton.applies (witness m) ∧ federation.applies (witness m) := by
  refine ⟨⟨⟨by simp [witness], by simp [witness], by simp [witness], rfl, rfl⟩, ?_⟩, ⟨⟨by simp [witness], rfl, rfl⟩, ?_⟩⟩ <;>
    (intro e he; cases he)

/-- The father of a girl of twelve who quarrels loudly in the street for want of his supervision, without mitigating circumstances: he is under čl. 5
st. 4 tač. k (at least 500 KM) and under čl. 40 st. 7 (100 KM, as if he had quarrelled). No fine meets both. -/
theorem conflict : GenuineConflict canton federation := by
  refine ⟨witness false, ⟨(both_apply false).1, (both_apply false).2, ?_⟩, unsettled⟩
  rintro c ⟨h1, h2⟩
  have h2 := h2 _ rfl
  simp [Range.Admits, witness, km] at h1 h2
  omega

/-- With mitigating circumstances the floors go down to 30 KM (čl. 19) and a fine of 100 KM meets both duties … -/
theorem no_collision_if_mitigated : ¬ Collide canton federation (witness true) := by
  rintro ⟨_, _, h⟩
  refine h (km 100) ⟨by simp [Range.Admits, witness, km], ?_⟩
  intro r hr
  cases hr
  simp [Range.Admits, witness, km]

/-- … but the cantonal rule still allows fines the federal one does not: 1.000 KM. -/
theorem ceiling_even_if_mitigated (m : Bool) :
    ∃ c, (Range.mk (km 500) (km 1000)).Admits m c ∧ ¬ (Range.mk (km 100) (km 100)).Admits m c :=
  ⟨km 1000, by cases m <;> simp [Range.Admits, km]⟩

/-- Control: for a fight both ranges are 500 to 1.000 KM and nothing collides. -/
theorem no_collision_for_fight (s : Situation) (h : s.act = .fight) : ¬ Collide canton federation s := by
  rintro ⟨_, _, hn⟩
  have hc : (Range.mk (km 500) (km 1000)).Admits s.mitigated (km 500) := by cases s.mitigated <;> simp [Range.Admits, km]
  refine hn (km 500) ⟨hc, ?_⟩
  intro r hr
  rw [h] at hr
  cases hr
  exact hc

/-- Control: if 'od 100,00 KM' were only a least fine, a fine of 500 KM would meet both. The words of st. 1 give one sum. -/
theorem no_collision_if_floor_only : km 100 ≤ km 500 ∧ (Range.mk (km 500) (km 1000)).Admits false (km 500) := by
  simp [Range.Admits, km]

/-- Control: if the cantonal rule reached only minors of 14 to 18, for whom čl. 40 st. 8 lets a law fine the parents, no case would fall under both. -/
theorem no_collision_if_fourteen (s : Situation) : ¬ Collide { canton with scope := fun s => canton.scope s ∧ 14 ≤ s.age } federation s := by
  rintro ⟨⟨hc, _⟩, ⟨hf, _⟩, _⟩
  exact absurd hf.1 (Nat.not_lt.mpr hc.2)

/-- Control: if the want of care and the quarrel were two misdemeanours of the parent, each sum would bound a fine of its own (čl. 24). They are read as
one: the same person, the same omission, the same act of the child. -/
theorem no_collision_if_two :
    ∃ c : Nat × Nat, (Range.mk (km 500) (km 1000)).Admits false c.1 ∧ (Range.mk (km 100) (km 100)).Admits false c.2 :=
  ⟨(km 500, km 100), by simp [Range.Admits, km]⟩

end BihLaw.Findings.Bih2958CrossCheck
