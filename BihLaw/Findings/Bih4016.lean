import BihLaw.Definitions

/-!
# BIH-4016 (rejected): 'poklon' in the Una-Sana law on declaring officials' property (čl. 4 tač. k and čl. 13 st. 1)

Candidate `definition_defect`, `unsatisfiable`. Decided in MH-3535. Text: 17/22, 10/23, 20/24.

* čl. 4 tač. k: '„poklon“ u smislu ovog Zakona smatra se lična korist u vezi sa vršenjem javne dužnosti, a podrazumijeva: stvari, prava, usluge bez naknade, te neku drugu ličnu korist datu ili obećanu nosiocu javne funkcije ili drugom licu
  iz člana 1. ovog Zakona. …'
* čl. 13 st. 1: 'Poklonom u smislu ovog Zakona smatra se lična korist u vezi sa vršenjem javne dužnosti, odnosno obavljanjem poslova svog radnog mjesta, a podrazumijeva: stvari, prava, usluge bez naknade, te neku drugu ličnu korist datu ili
  obećanu nosiocu javne funkcije.'

Read as two full definitions they fail on a benefit given to a managing civil servant or to a relative (`full_unsatisfiable`). But the act does not treat čl. 13 st. 1 as the full list of receivers. The next paragraphs of the same article
call 'poklon' what the managing civil servant gets: he may keep a 'poklon' up to 200 KM (st. 2), may not keep those above and must hand them over (st. 4), may not take money (st. 5), must ask for a bill (st. 6). He is no 'nosilac javne
funkcije' (čl. 1 st. 1 and čl. 4 tač. e, n name him apart), so with st. 1 closed all these rules would have nothing to govern for him, and the words of st. 1 on 'poslova svog radnog mjesta' no use. St. 8 adds persons who take a gift for
either. So st. 1 repeats čl. 4 tač. k in short and does not shut out the other receivers named there (`description_satisfiable`, `description_determined`). An inference from the article, not a clause; the same ground as in BIH-0419.

What a relative must do with a gift he keeps for himself the act does not say (st. 4 binds the official); that is no matter of the definition.
-/

namespace BihLaw.Findings.Bih4016

open BihLaw BihLaw.Definitions

def usk (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 17/22 – prečišćeni tekst, 10/23, 20/24", article }

inductive Term where
  | poklon
  deriving DecidableEq, Repr

/-- To whom a benefit is given or promised. -/
inductive Receiver where
  /-- 'nosilac javne funkcije' -/
  | officeHolder
  /-- 'rukovodeći državni službenik' (čl. 1 st. 1, čl. 4 tač. e) -/
  | managingCivilServant
  /-- a close relative in the office-holder's household (čl. 1 st. 3) -/
  | relative
  | other
  deriving DecidableEq, Repr

/-- A benefit ('stvari, prava, usluge bez naknade', another personal benefit), given or promised. -/
structure Korist where
  /-- 'u vezi sa vršenjem javne dužnosti', for a civil servant 'odnosno obavljanjem poslova svog radnog mjesta' -/
  uVeziSDuznoscu : Bool
  receiver : Receiver
  deriving DecidableEq, Repr

/-- How čl. 13 st. 1 is read. -/
inductive Reading where
  /-- a full definition: only the 'nosilac javne funkcije' receives gifts -/
  | full
  /-- a short form of čl. 4 tač. k, with no force of its own on who receives (the reading followed) -/
  | description
  deriving DecidableEq, Repr

def def4k : Definition Term Korist :=
  { term := .poklon, source := usk "čl. 4 tač. k", scope := "u smislu ovog Zakona",
    quote := "„poklon“ u smislu ovog Zakona smatra se lična korist u vezi sa vršenjem javne dužnosti, a podrazumijeva: stvari, prava, usluge bez naknade, te neku drugu ličnu korist datu ili obećanu nosiocu javne funkcije ili drugom licu iz člana 1. ovog Zakona.",
    meaning := fun _ x => x.uVeziSDuznoscu && decide (x.receiver ≠ .other) }

def def13 (r : Reading) : Definition Term Korist :=
  { term := .poklon, source := usk "čl. 13 st. 1", scope := "u smislu ovog Zakona",
    quote := "Poklonom u smislu ovog Zakona smatra se lična korist u vezi sa vršenjem javne dužnosti, odnosno obavljanjem poslova svog radnog mjesta, a podrazumijeva: stvari, prava, usluge bez naknade, te neku drugu ličnu korist datu ili obećanu nosiocu javne funkcije.",
    meaning := fun m x => match r with
      | .full => x.uVeziSDuznoscu && decide (x.receiver = .officeHolder)
      | .description => m .poklon x }

def poklon (r : Reading) : DefinitionSet Term Korist :=
  { defs := [def4k, def13 r],
    defined := by intro t; cases t; exact ⟨def4k, by simp, rfl⟩,
    readings := [
      { words := "datu ili obećanu nosiocu javne funkcije",
        source := usk "čl. 13 st. 1",
        taken := match r with
          | .full => "the only receiver of a gift"
          | .description => "the usual receiver; čl. 4 tač. k names them all",
        why := "čl. 13 st. 2, 4, 5 and 6 rule on the 'poklon' a managing civil servant gets, who is no 'nosilac javne funkcije'" },
      { words := "Pokloni primljeni od bliskog srodnika, kao i pokloni čija vrijednost ne prelazi 200,00 KM nisu obuhvaćeni ovim Zakonom",
        source := usk "čl. 4 tač. k",
        taken := "says which gifts the law leaves alone, not what a gift is",
        why := "the sentence itself calls them 'pokloni', as čl. 13 st. 2 does" }] }

/-- A hunting trip given to a managing civil servant for the work of his post. -/
def putovanje : Korist := { uVeziSDuznoscu := true, receiver := .managingCivilServant }

/-- Control: the candidate's reading. With čl. 13 st. 1 closed, no meaning satisfies both. -/
theorem full_unsatisfiable : DefinitionUnsatisfiable (poklon .full) := by
  apply unsatisfiable_of
  intro m hm
  have h4 := congrFun (hm def4k (by simp [poklon])) putovanje
  have h13 := congrFun (hm (def13 .full) (by simp [poklon])) putovanje
  simp only [def4k, def13, putovanje] at h4 h13
  rw [h4] at h13
  exact absurd h13 (by decide)

/-- On that reading čl. 13 st. 1 would also leave the rules of st. 2, 4, 5 and 6 without any gift to a managing civil servant. -/
theorem full_empties_civil_servant_rules (m : Term → Korist → Bool) (x : Korist) (h : x.receiver = .managingCivilServant) :
    (def13 .full).meaning m x = false := by
  simp [def13, h]

def meaning4k : Term → Korist → Bool
  | .poklon => def4k.meaning (fun _ _ => false)

/-- The reading followed: the definitions have a meaning, that of čl. 4 tač. k. -/
theorem description_satisfiable : ¬ DefinitionUnsatisfiable (poklon .description) :=
  not_unsatisfiable_of_satisfied (m := meaning4k) (by
    intro d hd
    simp only [poklon, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl <;> rfl)

/-- … and only that one. -/
theorem description_determined : (poklon .description).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂
  have o₁ := h₁ def4k (by simp [poklon])
  have o₂ := h₂ def4k (by simp [poklon])
  intro t
  cases t
  rw [o₁, o₂]
  rfl

end BihLaw.Findings.Bih4016
