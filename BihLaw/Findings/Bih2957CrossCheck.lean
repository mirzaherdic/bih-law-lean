import BihLaw.Defeasible

/-!
# BIH-2957, blind cross-check (MH-2739)

Independent second formalization, from the claim and the corpus text only. The public order law of the Kanton Središnja Bosna fines a parent for the
misdemeanour a minor committed for want of care (čl. 8 tač. o, p); the misdemeanour law of the Federation punishes the parent of a child under 14 for
the child's misdemeanour as if the parent had committed it (čl. 40 st. 7). For a fight in public the second range ends at 1.500 KM, the first at 500 KM
(1.000 KM at night).
-/

namespace BihLaw.Findings.Bih2957CrossCheck

/-- SBK Zakon o prekršajima protiv javnog reda i mira, at the article given. -/
def zjrm (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o prekršajima protiv javnog reda i mira Kantona Središnja Bosna"
    gazette := "Službene novine Srednjobosanskog kantona 3/10", article }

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
  /-- čl. 8 tač. a: 'svađom, vikom, nepristojnim ili drskim ponašanjem' in a public place -/
  | quarrel
  /-- čl. 8 tač. b: 'sudjelovanjem u tuči, zlostavljanjem ili fizičkim napadom na drugoga' in a public place -/
  | fight
  /-- čl. 8 tač. c: 'naročito drskim ponašanjem, grubim vrijeđanjem' in a public place -/
  | veryInsolent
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
  /-- 'u vremenu od 23,00 do 06,00 sati' -/
  atNight : Bool
  /-- čl. 19 of the FBiH law: no graver consequences, and mitigating circumstances -/
  mitigated : Bool

/-- Čl. 9: tač. a, 100 to 500 KM for čl. 8 tač. a; tač. b, 200 to 1.000 KM for tač. c; tač. c, 300 to 1.500 KM for tač. b. Ranges of other
regulations are not modelled. -/
def rangeOfAct : ChildAct → Option Range
  | .quarrel => some ⟨km 100, km 500⟩
  | .veryInsolent => some ⟨km 200, km 1000⟩
  | .fight => some ⟨km 300, km 1500⟩
  | .otherRegulation => none

/-- The act is 'prekršaj protiv javnog reda i mira propisan ovim zakonom'. -/
def ofThisLaw (a : ChildAct) : Prop := a ≠ .otherRegulation

/-- Čl. 8 tač. p with čl. 9 tač. b: 'roditelji, usvojitelj i skrbnik maloljetnika mlađeg od 16 godina, koji je u vremenu od 23,00 do 06,00 sati
počinio prekršaj protiv javnog reda i mira propisan ovim zakonom, ako je činjenje prekršaja posljedica njihova propuštanja dužne skrbi o maloljetniku, a
u mogućnosti su da takav nadzor obavljaju': 200 to 1.000 KM. -/
def cantonNight : Norm Situation Nat where
  source := zjrm "čl. 8 tač. p, čl. 9 tač. b"
  scope s := s.age < 16 ∧ s.atNight = true ∧ ofThisLaw s.act ∧ s.careNeglected = true ∧ s.able = true
  deontic := .duty fun s c => (Range.mk (km 200) (km 1000)).Admits s.mitigated c

/-- Čl. 8 tač. o with čl. 9 tač. a: 'roditelji, usvojitelj, odnosno skrbnik maloljetnika koji je počinio prekršaj protiv javnog reda i mira propisan
ovim zakonom, ako je činjenje prekršaja posljedica njihova propuštanja dužne skrbi o maloljetniku, a u mogućnosti su da takav nadzor obavljaju': 100 to
500 KM. 'Maloljetnik' has no lower age here; tač. p takes the night cases of minors under 16. -/
def canton : Norm Situation Nat where
  source := zjrm "čl. 8 tač. o, čl. 9 tač. a"
  scope s := s.age < 18 ∧ ofThisLaw s.act ∧ s.careNeglected = true ∧ s.able = true
  exceptions := [{ source := zjrm "čl. 8 tač. p, čl. 9 tač. b", holds := fun s => s.age < 16 ∧ s.atNight = true }]
  deontic := .duty fun s c => (Range.mk (km 100) (km 500)).Admits s.mitigated c

/-- Čl. 40 st. 7: 'Kada je maloljetnik koji nije navršio 14 godina počinio prekršaj zbog propuštanja dužnog nadzora roditelja, usvojitelja, odnosno
staratelja, a ove osobe su bile u mogućnosti da takav nadzor vrše, roditelj, usvojitelj ili staratelj maloljetnika bit će kažnjen za prekršaj kao da ga
je sam učinio.' The fine is the one laid down for the child's own misdemeanour (here čl. 9 of the cantonal law), and the court may use the whole of its range. The paragraph itself speaks of a misdemeanour of a child
under 14, though none can be tried (st. 2).

`overrides`: čl. 113 st. 2, 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.' It names the
law to apply; across legal orders it does not make the cantonal rule lawful, so it does not settle the pair. -/
def federation : Norm Situation Nat where
  source := zop "čl. 40 st. 7, čl. 113 st. 2"
  enacted := 20140814
  scope s := s.age < 14 ∧ s.supervisionNeglected = true ∧ s.able = true
  overrides src := src.rank = .law
  deontic := .permission fun s c => ∃ r, rangeOfAct s.act = some r ∧ r.Admits s.mitigated c

/-- A boy of twelve, left without supervision by his mother, who was at home and could have watched him, takes part in a fight in a square. -/
def witness (night mitigated : Bool) : Situation :=
  { adult := .parent, age := 12, act := .fight, careNeglected := true, supervisionNeglected := true, able := true
    atNight := night, mitigated }

theorem unsettled : ¬ Settled federation canton ∧ ¬ Settled canton federation :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- By day, with or without mitigating circumstances: čl. 40 st. 7 lets the court fine the mother 1.000 KM, as if she had fought; the cantonal rule on
parents ends at 500 KM. -/
theorem conflict_at (m : Bool) : GenuineConflictAt federation canton (witness false m) := by
  refine ⟨⟨⟨⟨by simp [witness], rfl, rfl⟩, ?_⟩, ⟨⟨by simp [witness], by simp [ofThisLaw, witness], rfl, rfl⟩, ?_⟩, ?_⟩, unsettled⟩
  · intro e he; cases he
  · intro e he
    simp only [canton, List.mem_singleton] at he
    subst he
    simp [witness]
  · refine ⟨km 1000, ⟨⟨km 300, km 1500⟩, rfl, ?_⟩, ?_⟩ <;> cases m <;> simp [Range.Admits, witness, km]

/-- The mother whose son of twelve fights in a public square by day because she did not watch him, though she could: she is under čl. 8 tač. o of the
cantonal law (a minor's misdemeanour, want of care) and under čl. 40 st. 7 (a child under 14, want of supervision). -/
theorem conflict : GenuineConflict federation canton := ⟨witness false false, conflict_at false⟩

/-- The same at night, against čl. 8 tač. p: 1.500 KM is allowed by one and above the 1.000 KM of the other. -/
theorem conflict_night : GenuineConflict federation cantonNight := by
  refine ⟨witness true false, ⟨⟨⟨by decide, rfl, rfl⟩, ?_⟩, ⟨⟨by decide, rfl, by simp [ofThisLaw, witness], rfl, rfl⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he; cases he
  · intro e he; cases he
  · exact ⟨km 1500, ⟨⟨km 300, km 1500⟩, rfl, by simp [Range.Admits, witness, km]⟩, by simp [Range.Admits, witness, km]⟩

/-- Control: for a quarrel (čl. 8 tač. a) both ranges are 100 to 500 KM and nothing collides, so the conflict lies in the graver act. -/
theorem no_collision_for_quarrel (s : Situation) (h : s.act = .quarrel) : ¬ Collide federation canton s := by
  rintro ⟨_, _, c, ⟨r, hr, hc⟩, hn⟩
  rw [h] at hr
  cases hr
  exact hn hc

/-- Control: if 'maloljetnik' in the cantonal law meant only minors of 14 to 18, for whom čl. 40 st. 8 lets a law fine the parents, no case would fall
under both. The text has no such limit, and tač. p says only 'mlađeg od 16 godina'. -/
theorem no_collision_if_fourteen (s : Situation) : ¬ Collide federation { canton with scope := fun s => canton.scope s ∧ 14 ≤ s.age } s := by
  rintro ⟨⟨hf, _⟩, ⟨hc, _⟩, _⟩
  exact absurd hf.1 (Nat.not_lt.mpr hc.2)

/-- Control: if the parent's want of care and the child's fight were two misdemeanours of the parent, each range would bound a fine of its own (čl. 24)
and 500 KM with 1.500 KM would honour both. They are read as one: the same person, the same omission, the same act of the child. -/
theorem no_collision_if_two (m : Bool) :
    ∃ c : Nat × Nat, (Range.mk (km 100) (km 500)).Admits m c.1 ∧ (Range.mk (km 300) (km 1500)).Admits m c.2 :=
  ⟨(km 500, km 1500), by cases m <;> simp [Range.Admits, km]⟩

end BihLaw.Findings.Bih2957CrossCheck
