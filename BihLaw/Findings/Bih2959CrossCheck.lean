import BihLaw.Defeasible

/-!
# BIH-2959, blind cross-check (MH-2739)

Independent second formalization, from the claim and the corpus text only. The public order law of Kanton 10 fines whoever quarrels in public 100 to
300 KM and the parent of a minor who does so for want of care 300 to 600 KM. The misdemeanour law of the Federation punishes the parent of a child
under 14 for the child's misdemeanour as if the parent had committed it (čl. 40 st. 7), so within 100 to 300 KM. The two meet at 300 KM only, so each
allows what the other forbids.
-/

namespace BihLaw.Findings.Bih2959CrossCheck

/-- Kanton 10 Zakon o javnom redu i miru, at the article given. -/
def zjrm (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o javnom redu i miru"
    gazette := "Narodne novine Hercegbosanske županije 6/23, 7/23", article }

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
  /-- čl. 4: 'svađom, vikom, vrijeđanjem, omalovažavanjem, nepristojnim ili drskim ponašanjem' in a public place -/
  | quarrel
  /-- čl. 5 st. 2: 'drugog udari ili vrši nasilje nad drugim ili sudjeluje u tučnjavi' in a public place -/
  | fight
  /-- čl. 33 st. 2: an order limiting movement or staying in a place is not obeyed -/
  | orderDisobeyed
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
  /-- the act was done 'u sastavu grupe' (three or more, čl. 2 st. 1 tač. l), masked, or on one of the grounds or against one of the persons of the
  graver paragraph -/
  graver : Bool
  /-- čl. 19 of the FBiH law: no graver consequences, and mitigating circumstances -/
  mitigated : Bool

/-- Čl. 4 st. 1 and 2: 100 to 300, graver 300 to 600 KM. Čl. 5 st. 2 and 4: 300 to 500, graver 500 to 1.000 KM. Čl. 33 st. 2 and 5: 400 to 600, in a
group or masked 800 to 1.200 KM. Ranges of other regulations are not modelled. -/
def rangeOfAct : ChildAct → Bool → Option Range
  | .quarrel, false => some ⟨km 100, km 300⟩
  | .quarrel, true => some ⟨km 300, km 600⟩
  | .fight, false => some ⟨km 300, km 500⟩
  | .fight, true => some ⟨km 500, km 1000⟩
  | .orderDisobeyed, false => some ⟨km 400, km 600⟩
  | .orderDisobeyed, true => some ⟨km 800, km 1200⟩
  | .otherRegulation, _ => none

/-- Čl. 31 st. 2: 'Roditelj, usvojitelj ili staratelj maloljetnika ili štićenika koji je učinio prekršaj protiv javnog reda i mira propisan ovim Zakonom,
ako je izvršenje prekršaja posljedica propuštanja dužnog staranja o maloljetniku ili štićeniku, a u mogućnosti je da takvo staranje obavlja, kaznit će se
novčanom kaznom u iznosu od 300,00 KM do 600,00 KM.' 'Maloljetnik' has no lower age. -/
def canton : Norm Situation Nat where
  source := zjrm "čl. 31 st. 2"
  enacted := 20230802
  scope s := s.age < 18 ∧ s.act ≠ .otherRegulation ∧ s.careNeglected = true ∧ s.able = true
  deontic := .duty fun s c => (Range.mk (km 300) (km 600)).Admits s.mitigated c

/-- The same rule as the power it gives the court: any fine of the range. -/
def cantonPower : Norm Situation Nat :=
  { canton with deontic := .permission fun s c => (Range.mk (km 300) (km 600)).Admits s.mitigated c }

/-- Čl. 40 st. 7: 'Kada je maloljetnik koji nije navršio 14 godina počinio prekršaj zbog propuštanja dužnog nadzora roditelja, usvojitelja, odnosno
staratelja, a ove osobe su bile u mogućnosti da takav nadzor vrše, roditelj, usvojitelj ili staratelj maloljetnika bit će kažnjen za prekršaj kao da ga
je sam učinio.' The fine is the one laid down for the child's own misdemeanour (here čl. 4, 5 or 33 of the cantonal law), and the court may use the whole of its range. The paragraph itself speaks of a misdemeanour of a child
under 14, though none can be tried (st. 2).

`overrides`: čl. 113 st. 2, 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.' It names the
law to apply; across legal orders it does not make the cantonal rule lawful, so it does not settle the pair. -/
def federation : Norm Situation Nat where
  source := zop "čl. 40 st. 7, čl. 113 st. 2"
  enacted := 20140814
  scope s := s.age < 14 ∧ s.supervisionNeglected = true ∧ s.able = true
  overrides src := src.rank = .law
  deontic := .permission fun s c => ∃ r, rangeOfAct s.act s.graver = some r ∧ r.Admits s.mitigated c

/-- The same rule as the bound it sets. -/
def federationBound : Norm Situation Nat :=
  { federation with deontic := .duty fun s c => ∀ r, rangeOfAct s.act s.graver = some r → r.Admits s.mitigated c }

/-- A boy of twelve does `act` because his mother, who could have looked after him, did not. -/
def witness (act : ChildAct) (graver mitigated : Bool) : Situation :=
  { adult := .parent, age := 12, act, careNeglected := true, supervisionNeglected := true, able := true, graver, mitigated }

theorem canton_applies {a : ChildAct} (h : a ≠ .otherRegulation) (g m : Bool) : canton.applies (witness a g m) :=
  ⟨⟨by simp [witness], h, rfl, rfl⟩, by intro e he; cases he⟩

theorem federation_applies (a : ChildAct) (g m : Bool) : federation.applies (witness a g m) :=
  ⟨⟨by simp [witness], rfl, rfl⟩, by intro e he; cases he⟩

theorem unsettled : ¬ Settled federation canton ∧ ¬ Settled canton federation :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The mother of a boy of twelve who, alone, quarrels loudly in the street for want of her care, without mitigating circumstances: čl. 40 st. 7 allows a
fine of 150 KM, as if she had quarrelled (čl. 4 st. 1); čl. 31 st. 2 asks for at least 300 KM. -/
theorem conflict : GenuineConflict federation canton :=
  ⟨witness .quarrel false false,
    ⟨federation_applies _ _ _, canton_applies (by decide) _ _, km 150, ⟨⟨km 100, km 300⟩, rfl, by simp [Range.Admits, witness, km]⟩,
      by simp [Range.Admits, witness, km]⟩, unsettled⟩

/-- The other side of the same case, with or without mitigating circumstances: čl. 31 st. 2 allows 600 KM, čl. 40 st. 7 ends at 300 KM. -/
theorem conflict_ceiling (m : Bool) : GenuineConflictAt cantonPower federationBound (witness .quarrel false m) := by
  refine ⟨⟨canton_applies (by decide) _ _, federation_applies _ _ _, km 600, ?_, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · cases m <;> simp [Range.Admits, witness, km]
  · intro h
    have := h _ rfl
    cases m <;> simp [Range.Admits, km] at this

/-- An order not to stay in a place, disobeyed in a group (čl. 33 st. 5): čl. 40 st. 7 asks for 800 KM or more, čl. 31 st. 2 for 600 KM or less, so not
even one fine meets both. -/
theorem conflict_group : GenuineConflict canton federationBound := by
  refine ⟨witness .orderDisobeyed true false, ⟨canton_applies (by decide) _ _, federation_applies _ _ _, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  rintro c ⟨h1, h2⟩
  have h2 := h2 _ rfl
  simp [Range.Admits, witness, km] at h1 h2
  omega

/-- Control: in the graver form of the quarrel (čl. 4 st. 2) both ranges are 300 to 600 KM and nothing collides. -/
theorem no_collision_if_graver (s : Situation) (h : s.act = .quarrel) (hg : s.graver = true) : ¬ Collide federation canton s := by
  rintro ⟨_, _, c, ⟨r, hr, hc⟩, hn⟩
  rw [h, hg] at hr
  cases hr
  exact hn hc

/-- Control: if the cantonal rule reached only minors of 14 to 18, for whom čl. 40 st. 8 lets a law fine the parents, no case would fall under both. -/
theorem no_collision_if_fourteen (s : Situation) : ¬ Collide federation { canton with scope := fun s => canton.scope s ∧ 14 ≤ s.age } s := by
  rintro ⟨⟨hf, _⟩, ⟨hc, _⟩, _⟩
  exact absurd hf.1 (Nat.not_lt.mpr hc.2)

/-- Control: if the want of care and the quarrel were two misdemeanours of the parent, each range would bound a fine of its own (čl. 24). They are read
as one: the same person, the same omission, the same act of the child. (Even as one, 300 KM alone lies in both ranges.) -/
theorem no_collision_if_two :
    ∃ c : Nat × Nat, (Range.mk (km 300) (km 600)).Admits false c.1 ∧ (Range.mk (km 100) (km 300)).Admits false c.2 :=
  ⟨(km 500, km 150), by simp [Range.Admits, km]⟩

end BihLaw.Findings.Bih2959CrossCheck
