import BihLaw.Defeasible

/-!
# BIH-4253: a declaration of property on paper only in Kanton Sarajevo, allowed (law čl. 18b st. 1) vs both forms required (decree on the Register čl. 10 st. 1)

Formalized in MH-3687.

**The law** (18/19, 12/22; čl. 18a and 18b in force 1. 4. 2022).
* čl. 18b st. 1: 'Nosioci javne funkcije, osim na Obrascu prijave imovine iz člana 18a. ovog zakona, prijavu podataka o imovini mogu podnositi i na elektronskom obrascu koji je dostupan na internetskoj stranici Ureda'.
* st. 2: 'Nosilac javne funkcije koji prijavljuje imovinu na elektronskom obrascu …' So some do and some do not. čl. 18a: the paper form is a part of the law.
* čl. 24 has the Government regulate 'oblik, sadržaj i način vođenja Registra, kao i druga pitanja od značaja za vođenje Registra'; how the forms are filled in is left to the Office's instruction (čl. 18b st. 5).

**The decree** (25/19, 19/22; čl. 10 in force 20. 5. 2022) čl. 10 st. 1: 'Nosilac javne funkcije prijavu podataka o imovini podnosi Uredu na Obrascu prijave imovine i elektronskom obrascu iz člana 18b. Zakona.' St. 2: 'Oba obrasca dostupna su …'; st. 4 and 6
have the official start the electronic declaration and hand in its print; čl. 4 st. 3 records both forms.

**Reading.** 'Mogu' makes the electronic form an option, so an official who files on paper alone does what the law allows. That is read from the word, not said in a sentence of its own. If the law only opened a second way and left it to others
whether both are needed, nothing collides (`no_conflict_if_law_only_opens_a_way`).

Law and bylaw of one canton: the law is the norm to apply, and the decree is unlawful where it collides.
-/

namespace BihLaw.Findings.Bih4253

/-- Somebody who declares property to the Office since 20 May 2022, when both texts are in force. -/
structure Case where
  /-- 'nosilac javne funkcije' (law čl. 4) -/
  publicOffice : Bool
  deriving Repr, DecidableEq

/-- Conduct: the forms on which the declaration is filed. -/
structure Filing where
  /-- the form annexed to the law (čl. 18a) -/
  paper : Bool
  /-- the electronic form, filled in, printed, signed and handed in (čl. 18b st. 2, 3) -/
  electronic : Bool
  deriving Repr, DecidableEq

def lawSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 18/19, 12/22", article := "čl. 18b st. 1" }

def decreeSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Uredba o uspostavljanju i vođenju Registra ličnih podataka o imovini i postupku provjere imovine nosioca javnih funkcija u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 25/19, 19/22", article := "čl. 10 st. 1" }

/-- Law čl. 18b st. 1 with čl. 18a, quoted above. Condition: a holder of public office. Allows: a declaration on the paper form, with or without the electronic one. -/
def electronicOptional : Norm Case Filing :=
  { source := lawSource
    enacted := 20220401
    scope := fun s => s.publicOffice = true
    deontic := .permission fun _ c => c.paper = true }

/-- Decree čl. 10 st. 1, quoted above. Condition: a holder of public office. Compliant: both forms. -/
def bothForms : Norm Case Filing :=
  { source := decreeSource
    enacted := 20220520
    scope := fun s => s.publicOffice = true
    deontic := .duty fun _ c => c.paper = true ∧ c.electronic = true }

def witness : Case := { publicOffice := true }

def paperOnly : Filing := { paper := true, electronic := false }

theorem unsettled : ¬ Settled electronicOptional bothForms ∧ ¬ Settled bothForms electronicOptional :=
  unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)

/-- An official files the yearly declaration on the paper form and leaves the electronic one alone. The law lets officials use the electronic form and does not oblige them; the decree has the declaration filed on both. -/
theorem conflict : GenuineConflict electronicOptional bothForms :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      paperOnly, rfl, fun h => Bool.noConfusion h.2⟩,
    unsettled⟩

/-- The law is the norm to apply. -/
theorem law_prevails : PrevailsBy .superior electronicOptional bothForms :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-! ## Controls -/

/-- Čl. 18b st. 1 if it only said that the electronic form may be used beside the paper one, and nothing on leaving it out. -/
def opensAWay : Norm Case Filing :=
  { electronicOptional with deontic := .permission fun _ c => c.paper = true ∧ c.electronic = true }

theorem no_conflict_if_law_only_opens_a_way : ¬ GenuineConflict opensAWay bothForms :=
  fun ⟨_, h, _⟩ => h.2.2.elim fun _ hc => hc.2 hc.1

/-- Decree čl. 10 st. 1 if 'i' listed two ways of which the official takes one. 'Podnosi', 'Oba obrasca' and čl. 4 st. 3 speak against it. -/
def eitherForm : Norm Case Filing :=
  { bothForms with deontic := .duty fun _ c => c.paper = true ∨ c.electronic = true }

theorem no_conflict_if_either_form : ¬ GenuineConflict electronicOptional eitherForm :=
  fun ⟨_, h, _⟩ => h.2.2.elim fun _ hc => hc.2 (Or.inl hc.1)

end BihLaw.Findings.Bih4253
