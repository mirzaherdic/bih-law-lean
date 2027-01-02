import BihLaw.Defeasible

/-!
# BIH-4181: the statement of means of an applicant by status, free legal aid in Zeničko-dobojski kanton

Zakon o pružanju besplatne pravne pomoći (Službene novine Zeničko-dobojskog kantona 1/14):

* Čl. 13: 'Pravo na besplatnu pravnu pomoć po osnovu statusa ostvaruje: … h) … ratni vojni invalid … u stvarima zaštite i ostvarivanju njegovih prava po tim osnovama'. No want of means is asked.
* Čl. 16 st. 2: 'Podnosilac zahtjeva uz zahtjev prilaže svoju ovjerenu pisanu izjavu … o imovinskom stanju …'
* Čl. 51: 'obrazac izjave o imovinskom stanju … donosi Ministar'. So the law itself wants a form for the statement; it does not say that the form declares want of means.
* Čl. 16 st. 3: 'Za tačnost podataka navedenih u zahtjevu podnosilac zahtjeva odgovara krivično i materijalno.'

Pravilnik o obrascima, načinu vođenja i sadržaju evidencija o pruženoj besplatnoj pravnoj pomoći (Službene novine Zeničko-dobojskog kantona 2/14):

* Čl. 4: 'Ovjerena pisana izjava o imovinskom stanju prilaže se na obrascima koji su sastavni dio ovog pravilnika, i to: Obrazac 3 …'
* Obrazac 3: 'pod punom materijalnom i krivičnom odgovornošću IZJAVLJUJEM Ja ___ ne posjedujem sredstva da platim punomoćnika i/ili radnje punomoćnika, te troškove postupka bez štete za nužno
  izdržavanje sebe i svojih članova porodičnog domaćinstva …'. The share of the average pay is a blank, which any true figure can fill; the sentence on the means is printed.

**Does čl. 16 st. 2 reach an applicant by status? Read as yes.** It says 'podnosilac zahtjeva' without a limit; st. 1 before it speaks of 'uslova propisanih ovim zakonom', so of čl. 13 as of čl. 15; and
some statuses of čl. 13 turn on means too (a: permanent cash allowance; d: a pensioner without household members who have income). Against it: where the status asks for no means, the
statement proves nothing, and čl. 14 has a proof of its own for the status; and the form, which also declares the data 'tačni i istiniti', fits only who lacks the means. No clause decides.

**Three readings avoid the collision**, each proved below: čl. 16 st. 2 is meant for applicants of čl. 15 alone; the printed sentence may be corrected and the paper is still the form; čl. 16 st. 3 lays down
liability for the data of the request and orders no true statement.
-/

namespace BihLaw.Findings.Bih4181

open BihLaw

/-- An applicant for free legal aid. -/
structure Applicant where
  /-- The right is claimed by a status of čl. 13; otherwise by poor means (čl. 15). -/
  byStatus : Bool
  /-- The applicant cannot pay a representative and the costs without harm to the necessary upkeep of self and household. -/
  lacksMeans : Bool
  deriving DecidableEq, Repr

/-- What the applicant files beside the request. -/
structure Filing where
  /-- A certified written statement of the applicant's means is enclosed. -/
  statement : Bool
  /-- It is made on Obrazac 3. -/
  onForm : Bool
  /-- It declares that the applicant lacks the means to pay. -/
  declaresLack : Bool
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o pružanju besplatne pravne pomoći"
    gazette := "Službene novine Zeničko-dobojskog kantona 1/14", article := article }

def rulebook (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .bylaw
    act := "Pravilnik o obrascima, načinu vođenja i sadržaju evidencija o pruženoj besplatnoj pravnoj pomoći"
    gazette := "Službene novine Zeničko-dobojskog kantona 2/14", article := article }

/-- What the statement says of the means is true. -/
def Truthful (a : Applicant) (f : Filing) : Prop := f.declaresLack = true → a.lacksMeans = true

/-- Rulebook čl. 4 with Obrazac 3 (quoted above). No condition on the applicant. A statement of means that is enclosed is made on the form, with its printed sentence. -/
def form : Norm Applicant Filing :=
  { source := rulebook "čl. 4, Obrazac 3"
    scope := fun _ => True
    deontic := .duty fun _ f => f.statement = true → f.onForm = true ∧ f.declaresLack = true }

/-- Law čl. 16 st. 2, 3 (quoted above). No condition on the applicant. The statement is enclosed and is true: that st. 3 asks for this is an inference from the liability it lays down. -/
def trueStatement : Norm Applicant Filing :=
  { source := law "čl. 16 st. 2, 3"
    scope := fun _ => True
    deontic := .duty fun a f => f.statement = true ∧ Truthful a f }

/-- A war invalid with a good income asks for aid in a matter of that status. -/
def invalid : Applicant := { byStatus := true, lacksMeans := false }

/-- The war invalid must enclose a true statement of means, and the only form for it says that the means are lacking, which is false. A bylaw against its law: no rule reconciles them. -/
theorem conflict : GenuineConflict form trueStatement :=
  ⟨invalid, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
      fun _ h => Bool.noConfusion (h.2.2 (h.1 h.2.1).2)⟩,
    unsettled_of_rank_ne (by show Rank.bylaw ≠ Rank.law; decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails trueStatement form invalid :=
  (superior_beats_posterior (a := trueStatement) (b := form) (s := invalid) rfl (by show Rank.Above .law .bylaw; decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl trivial) (Norm.applies_of_no_exceptions rfl trivial)).2

/-- Čl. 16 st. 2 if it is meant only for applicants of čl. 15. -/
def trueStatementByMeans : Norm Applicant Filing :=
  { trueStatement with scope := fun a => a.byStatus = false }

/-- Control: then no applicant by status meets the collision, and neither does one of čl. 15 who has the condition claimed. What is left is a person of means who claims to have none: the form only has
them declare the condition they claim. -/
theorem no_collision_if_only_by_means (a : Applicant) (h : a.byStatus = true ∨ a.lacksMeans = true) :
    ¬ Collide form trueStatementByMeans a := by
  rintro ⟨_, ⟨hs, _⟩, hclash⟩
  cases h with
  | inl h => exact Bool.noConfusion (h.symm.trans hs)
  | inr h => exact hclash ⟨true, true, true⟩ ⟨fun _ => ⟨rfl, rfl⟩, rfl, fun _ => h⟩

/-- Rulebook čl. 4 if the printed sentence may be struck out or corrected. -/
def correctableForm : Norm Applicant Filing :=
  { form with deontic := .duty fun _ f => f.statement = true → f.onForm = true }

/-- Control: then the applicant files the form with a true sentence. -/
theorem no_conflict_if_correctable : ¬ GenuineConflict correctableForm trueStatement :=
  fun ⟨_, ⟨_, _, hclash⟩, _⟩ => hclash ⟨true, true, false⟩ ⟨fun _ => rfl, rfl, fun h => Bool.noConfusion h⟩

/-- Čl. 16 st. 2 alone, if st. 3 orders no true statement. -/
def anyStatement : Norm Applicant Filing :=
  { trueStatement with deontic := .duty fun _ f => f.statement = true }

/-- Control: then the two can both be kept, though the applicant signs a false sentence. -/
theorem no_conflict_if_liability_only : ¬ GenuineConflict form anyStatement :=
  fun ⟨_, ⟨_, _, hclash⟩, _⟩ => hclash ⟨true, true, true⟩ ⟨fun _ => ⟨rfl, rfl⟩, rfl⟩

end BihLaw.Findings.Bih4181
