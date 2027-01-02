import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4253, cross-check (MH-3948)

Second formalization, written without reading `BihLaw.Findings.Bih4253` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**Law of Kanton Sarajevo** (Službene novine Kantona Sarajevo 18/19, 12/22):

* čl. 18b st. 1: "Nosioci javne funkcije, osim na Obrascu prijave imovine iz člana 18a. ovog zakona, prijavu podataka o imovini
  mogu podnositi i na elektronskom obrascu koji je dostupan na internetskoj stranici Ureda".
* čl. 18b st. 2: the steps for the office-holder "koji prijavljuje imovinu na elektronskom obrascu".
* čl. 18a: "Obrazac prijave imovine iz čl. 8. i 17. stav (1) ovog zakona, sastavni je dio i prilog ovog zakona."

**Decree of the Government of Kanton Sarajevo** (Službene novine Kantona Sarajevo 25/19, 19/22):

* čl. 10 st. 1: "Nosilac javne funkcije prijavu podataka o imovini podnosi Uredu na Obrascu prijave imovine i elektronskom
  obrascu iz člana 18b. Zakona."

*Readings.*

* "Mogu … i" gives the electronic form as a further way. Who uses the paper form alone has declared as the law asks.
* "Podnosi … na Obrascu … i elektronskom obrascu" joins the two: the declaration is filed on both. St. 2 speaks of "Oba obrasca",
  and st. 3 to 6 say of each how it is filled in, signed and handed in. The word could be meant as a list of the two ways the law
  knows, since the decree cites čl. 18b: `no_collision_if_two_ways`. That is not what it says: it drops the law's "mogu".
* Law čl. 24 leaves the form and keeping of the register to the decree, not how many forms an office-holder files, and the law is
  above the decree in any case.
-/

namespace BihLaw.Findings.Bih4253CrossCheck

open BihLaw

structure Situation where
  /-- a person of čl. 4 tač. a to c who has to declare property (čl. 9 to 12) -/
  officeHolder : Bool
  mustDeclare : Bool
  /-- the day of the declaration, `YYYYMMDD` -/
  day : Nat
  deriving Repr, DecidableEq

/-- On which forms the declaration is handed in. -/
structure Conduct where
  paper : Bool
  electronic : Bool
  deriving Repr, DecidableEq

def lawKS (gazette article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Kantonu Sarajevo",
    gazette := gazette, article := article }

def decree (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Uredba o uspostavljanju i vođenju Registra ličnih podataka o imovini i postupku provjere imovine nosioca \
      javnih funkcija u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 25/19, 19/22", article := article }

/-- Čl. 18b st. 1: the paper form, and as an option the electronic one; either is a declaration. In force 1. 4. 2022. -/
def mayChoose : Norm Situation Conduct :=
  { source := lawKS "Službene novine Kantona Sarajevo 18/19, 12/22" "čl. 18b st. 1, čl. 18a",
    enacted := 20220401,
    scope := fun s => s.officeHolder = true ∧ s.mustDeclare = true ∧ 20220401 ≤ s.day,
    deontic := .permission fun _ c => c.paper = true ∨ c.electronic = true }

/-- Čl. 10 st. 1: "podnosi Uredu na Obrascu prijave imovine i elektronskom obrascu". In force 20. 5. 2022. -/
def bothForms : Norm Situation Conduct :=
  { source := decree "čl. 10 st. 1",
    enacted := 20220520,
    scope := fun s => s.officeHolder = true ∧ s.mustDeclare = true ∧ 20220520 ≤ s.day,
    deontic := .duty fun _ c => c.paper = true ∧ c.electronic = true }

def paperOnly : Conduct := { paper := true, electronic := false }

theorem collide_of (s : Situation) (ho : s.officeHolder = true) (hm : s.mustDeclare = true) (hd : 20220520 ≤ s.day) :
    Collide mayChoose bothForms s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨ho, hm, by omega⟩, Norm.applies_of_no_exceptions rfl ⟨ho, hm, hd⟩,
    paperOnly, Or.inl rfl, fun h => Bool.noConfusion h.2⟩

/-- A law and a decree: the later decree does not displace the law, and neither gives way by its words. -/
theorem unsettled : ¬ Settled mayChoose bothForms ∧ ¬ Settled bothForms mayChoose :=
  unsettled_of_rank_ne (by simp [mayChoose, bothForms, lawKS, decree]) (fun h => h) (fun h => h)

def witness : Situation := { officeHolder := true, mustDeclare := true, day := 20260215 }

/-- The witness: a councillor makes the yearly declaration on 15 February 2026 and hands in the signed paper form only. The law
leaves the electronic form to choice; the decree has the declaration filed on both. -/
theorem conflict : GenuineConflict mayChoose bothForms :=
  ⟨witness, collide_of witness rfl rfl (by decide), unsettled⟩

/-- The law is the one to apply (*lex superior*). -/
theorem law_prevails : PrevailsBy .superior mayChoose bothForms :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-- The collision does not need the electronic form alone to be enough: the paper form alone suffices. -/
def paperSuffices : Norm Situation Conduct := { mayChoose with deontic := .permission fun _ c => c.paper = true }

theorem conflict_paper_suffices : GenuineConflict paperSuffices bothForms :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
      paperOnly, rfl, fun h => Bool.noConfusion h.2⟩,
    unsettled_of_rank_ne (by simp [paperSuffices, mayChoose, bothForms, lawKS, decree]) (fun h => h) (fun h => h)⟩

/-- Control: the decree read as naming the two ways the law knows. -/
def twoWays : Norm Situation Conduct :=
  { bothForms with deontic := .duty fun _ c => c.paper = true ∨ c.electronic = true }

theorem no_collision_if_two_ways (s : Situation) : ¬ Collide mayChoose twoWays s :=
  fun ⟨_, _, _, h, hn⟩ => hn h

end BihLaw.Findings.Bih4253CrossCheck
