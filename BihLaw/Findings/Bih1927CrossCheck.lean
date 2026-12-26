import BihLaw.Defeasible

/-!
# BIH-1927, second formalization (MH-1743): one internal delivery book or one for each unit

Written without sight of the first module. Read in `corpus/`: the federal Pravilnik o kancelarijskom poslovanju (96/19, 91/23), čl. 1–8, 27, 28, 33, 45 and Obrazac 8; the cantonal
Pravilnik (1/21), čl. 1–5, 9, 10, 16, 46 and Obrazac 5; the two laws on the organisation of the administration.

**Both rulebooks bind the same bodies.** The federal one is made under čl. 153 of the federal Zakon o organizaciji organa uprave (35/05), which
names cantonal, municipal and city bodies, and čl. 145 st. 3 of that law orders office work to be kept as that rulebook lays down. The cantonal
one is made under čl. 131 st. 4 of the canton's law (9/06, 6/20) and has no clause that gives way to federal rules or claims priority. Two legal
orders, so neither *lex posterior* nor *lex specialis* orders them.
-/

namespace BihLaw.Findings.Bih1927CrossCheck

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 96/19, 91/23"
    article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21"
    article := article }

/-- A body to which both rulebooks apply (federal čl. 1; cantonal čl. 1 and 2) delivers files to its units. -/
structure Delivery where
  inCanton : Bool
  /-- how many units (or working bodies, or posts where there are no units) receive post for work and are named in the head's decision on the
  books (federal čl. 45 st. 4, cantonal čl. 16 st. 2) -/
  units : Nat

/-- Which book, by number, is used for each unit. -/
abbrev Books := Nat → Nat

/-- Every unit has a book of its own. -/
def OwnBooks (n : Nat) (b : Books) : Prop := ∀ i j, i < n → j < n → i ≠ j → b i ≠ b j

/-- One book serves all units. -/
def OneBook (n : Nat) (b : Books) : Prop := ∀ i j, i < n → j < n → b i = b j

/-- Čl. 45 st. 3: "Dostavljanje predmeta i akata u rad vrši se putem interne dostavne knjige, koja se vodi za svaku organizacionu jedinicu
odnosno radno tijelo ili radno mjesto kojima se pošta dostavlja u rad." Read as one book for each unit: the title page of form 8 (st. 5) has
one 'Broj organizacione jedinice', and none of the columns says to which unit a file went. St. 4 ("posebnim rješenjem određuje za koje će se
organizacione jedinice … voditi interne dostavne knjige") lets the head name the units, not join them in one book; the situation counts only
units the decision names, so nothing rests on how far st. 4 lets the head leave some out. -/
def bookForEach : Norm Delivery Books :=
  { source := federal "čl. 45 st. 3"
    enacted := 20191228
    scope := fun s => 0 < s.units
    deontic := .duty fun s b => OwnBooks s.units b }

/-- Čl. 16 st. 1: "… putem interne dostavne knjige, koja može biti jedna za sve ustrojbene jedinice ili radna mjesta kojima se pošta dostavlja u
rad, a može se voditi i za svaku ustrojbenu jedinicu ili radno mjesto kojima se pošta dostavlja u rad." -/
def oneOrEach : Norm Delivery Books :=
  { source := cantonal "čl. 16 st. 1"
    enacted := 20210214
    scope := fun s => s.inCanton = true ∧ 0 < s.units
    deontic := .permission fun s b => OneBook s.units b ∨ OwnBooks s.units b }

theorem unsettled : ¬ Settled oneOrEach bookForEach ∧ ¬ Settled bookForEach oneOrEach :=
  unsettled_of_order_ne (by simp [oneOrEach, bookForEach, cantonal, federal]) (fun h => h) (fun h => h)

/-- The collision in every body of the canton with two or more such units. -/
theorem collide_of (s : Delivery) (hc : s.inCanton = true) (hu : 2 ≤ s.units) : Collide oneOrEach bookForEach s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hc, by omega⟩, Norm.applies_of_no_exceptions rfl (show 0 < s.units by omega),
    fun _ => 1, Or.inl (fun _ _ _ _ => rfl), fun h => h 0 1 (by omega) (by omega) (by decide) rfl⟩

/-- **One book against a book for each unit.** A ministry of the canton with two units that receive post keeps a single internal delivery book:
čl. 16 st. 1 allows it, čl. 45 st. 3 asks for one book for each. -/
theorem conflict : GenuineConflict oneOrEach bookForEach :=
  ⟨⟨true, 2⟩, collide_of _ rfl (Nat.le_refl 2), unsettled⟩

/-! ## Controls -/

/-- A body with one such unit honours both. -/
theorem none_with_one_unit (s : Delivery) (hs : s.units = 1) : ¬ Collide oneOrEach bookForEach s := by
  intro h
  obtain ⟨b, _, hn⟩ := h.2.2
  apply hn
  intro i j hi hj hij
  omega

/-- Cantonal bodies can honour both by using the second option of čl. 16 st. 1, a book for each unit. -/
theorem second_option_honours_both (n : Nat) : ∃ b : Books, (OneBook n b ∨ OwnBooks n b) ∧ OwnBooks n b :=
  ⟨fun i => i, Or.inr (fun _ _ _ _ h => h), fun _ _ _ _ h => h⟩

/-- The reading not taken: if 'vodi se za svaku organizacionu jedinicu' asked only that every unit be covered by some book, nothing would
collide. The words of the cantonal čl. 16 st. 1, which set 'za svaku ustrojbenu jedinicu' against 'jedna za sve', speak against it. The form's one
unit number is weaker support: the cantonal form 5 has it too, though the cantonal rulebook allows one book for all. -/
theorem none_if_any_book_suffices (s : Delivery) :
    ¬ Collide oneOrEach { bookForEach with deontic := .duty fun _ _ => True } s := by
  intro h
  obtain ⟨_, _, hn⟩ := h.2.2
  exact hn trivial

end BihLaw.Findings.Bih1927CrossCheck
