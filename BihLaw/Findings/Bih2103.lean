import BihLaw.Defeasible

/-!
# BIH-2103: the third child in a private kindergarten when two siblings attend, free or 80 % (Kanton Sarajevo co-financing Programme 2026/27) — rejected

Formalized in MH-1530. Programme (Službene novine Kantona Sarajevo 16/26), 'Iznos i uvjeti sufinansiranja', three paragraphs in this order:

* KM 300: 'za porodice sa troje i više djece, za svako dijete, ukoliko dvoje djece već pohađa predškolsku ustanovu iznosi za cjelodnevni
  boravak 300,00 KM mjesečno i 150,00 KM ostvaruju djeca koja koriste usluge poludnevnog boravka'.
* Free: 'za porodice sa troje i više djece, za treće i svako naredno dijete, ukoliko dvoje djece iz iste porodice već pohađa predškolsku
  ustanovu je besplatno.'
* 80 %: 'za treće i svako naredno dijete iz porodica s troje ili više djece iznosi 80%, bez obzira da li prvo i drugo dijete pohađa
  predškolsku ustanovu.'

**Why there is no conflict.** The free place asks for everything the 80 % rule asks and, besides, that two children of the family attend. It is
strictly narrower and prevails as the special rule (`settled_eighty`); the same holds against KM 300, which covers the first and second child
too (`settled_threeHundred`). KM 300 and 80 % meet only in the case of the free place (`shared_case_is_free`), so no case is left without one answer.

**'Bez obzira da li'.** The words widen the conditions of the 80 % rule to a fact, whether the siblings attend; they do not name another
provision and do not say that the paragraph before gives way. After specialis they keep their use: the third child gets 80 % although neither
or only one sibling attends. Were they a clause of priority, specialis and the clause would point opposite ways (`genuine_if_priority_clause`), but the
free place would then never be granted by the rule meant to prevail over it, since the 80 % rule covers every case of it
(`eighty_covers_every_free_case`). A reading that leaves the paragraph before it without a single case is not taken. Čl. 8 st. 2 of the preschool
law, on which the Programme rests, points the same way: 'prednost se daje onom pravu, tumačenju ili djelovanju koje će najviše koristiti
interesu djeteta'.

The conditions common to all three paragraphs (contract with the institution, enrolment through EMIS, citizenship, address, parents'
payments) are left out of all three alike.
-/

namespace BihLaw.Findings.Bih2103

/-- A child for whom a place in a private kindergarten is co-financed under the Programme. -/
structure Place where
  /-- children in the family -/
  children : Nat
  /-- which child of the family this is: first, second, third … -/
  order : Nat
  /-- children of the family already attending a kindergarten -/
  attending : Nat
  /-- 'cjelodnevni boravak'; otherwise half-day -/
  fullDay : Bool
  /-- the monthly price, KM -/
  price : Nat
  deriving Repr

def programme : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Program sufinansiranja boravka djece predškolske dobi u privatnim predškolskim ustanovama na području Kantona Sarajevo u školskoj 2026/27. godini",
    gazette := "Službene novine Kantona Sarajevo 16/26", article := "Program" }

/-- The free place. Conditions: a family with three or more children, the third or a later child, two of the family already attend.
Compliant: the canton covers the whole price (KM a month). -/
def free : Norm Place Nat :=
  { source := programme
    scope := fun p => 3 ≤ p.children ∧ 3 ≤ p.order ∧ 2 ≤ p.attending
    deontic := .duty fun p paid => paid = p.price }

/-- The 80 % rule. Conditions: a family with three or more children, the third or a later child, whether or not the siblings attend.
Compliant: 80 % of the price. The text does not say of what the 80 % is counted; any other base also gives less than a free place. -/
def eighty : Norm Place Nat :=
  { source := programme
    scope := fun p => 3 ≤ p.children ∧ 3 ≤ p.order
    deontic := .duty fun p paid => 5 * paid = 4 * p.price }

/-- The KM 300 rule. Conditions: a family with three or more children, every child, two already attend. -/
def threeHundred : Norm Place Nat :=
  { source := programme
    scope := fun p => 3 ≤ p.children ∧ 2 ≤ p.attending
    deontic := .duty fun p paid => paid = if p.fullDay then 300 else 150 }

/-- The third child, full day at KM 600; the two older ones attend. -/
def third : Place := ⟨3, 3, 2, true, 600⟩

/-- The contents do collide: without a rule of priority the canton would owe KM 600 and KM 480. -/
theorem collide : Collide free eighty third :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, by decide⟩,
    fun c h => by have h1 : c = 600 := h.1; have h2 : 5 * c = 4 * 600 := h.2; omega⟩

/-- The free place is strictly narrower: a third child whose siblings stay at home is under the 80 % rule only. -/
theorem free_narrower : MoreSpecific free eighty :=
  ⟨fun _ h => ⟨h.1, h.2.1⟩, ⟨3, 3, 0, true, 600⟩, ⟨by decide, by decide⟩, fun h => absurd h.2.2 (by decide)⟩

theorem settled_eighty : Settled free eighty :=
  settled_specialis_within_act rfl rfl rfl free_narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Against KM 300: the second child of the family is under that rule only. -/
theorem settled_threeHundred : Settled free threeHundred :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.2⟩, ⟨3, 2, 2, true, 600⟩, ⟨by decide, by decide⟩, fun h => absurd h.2.1 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **BIH-2103 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict free eighty :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_eighty) h

theorem not_genuine_threeHundred : ¬ GenuineConflict free threeHundred :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_threeHundred) h

/-- KM 300 and 80 % meet only where the place is free, and there the free place prevails over both. -/
theorem shared_case_is_free (p : Place) (h3 : threeHundred.applies p) (h8 : eighty.applies p) :
    Prevails free threeHundred p ∧ Prevails free eighty p :=
  have hf : free.applies p := Norm.applies_of_no_exceptions rfl ⟨h3.1.1, h8.1.2, h3.1.2⟩
  ⟨⟨hf, h3, settled_threeHundred.1.elim fun β h => ⟨β, h.2⟩, settled_threeHundred.2⟩,
    ⟨hf, h8, settled_eighty.1.elim fun β h => ⟨β, h.2⟩, settled_eighty.2⟩⟩

/-! ## What the rejection rests on -/

/-- The 80 % rule covers every case of the free place: if it prevailed, no place would ever be free. -/
theorem eighty_covers_every_free_case (p : Place) (h : free.applies p) : eighty.applies p :=
  Norm.applies_of_no_exceptions rfl ⟨h.1.1, h.1.2.1⟩

/-- 'Bez obzira da li' read as a clause of priority over the paragraph before it. -/
def eightyWithPriority : Norm Place Nat := { eighty with overrides := fun src => src = programme }

/-- On that reading the clause and specialis point opposite ways and nothing settles the pair. -/
theorem genuine_if_priority_clause : GenuineConflict free eightyWithPriority :=
  ⟨third, ⟨collide.1, Norm.applies_of_no_exceptions rfl ⟨by decide, by decide⟩, collide.2.2⟩,
    fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩), fun h => h.2 .specialis ⟨rfl, rfl, free_narrower⟩⟩

end BihLaw.Findings.Bih2103
