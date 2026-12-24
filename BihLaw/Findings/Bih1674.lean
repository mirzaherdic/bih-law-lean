import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1674: records in a depot of a pharmacy: only the record of the consumption of medicines (FBiH Zakon o apotekarskoj djelatnosti čl. 50 st. 2) vs also the record of medicines dispensed on a repeat prescription (FBiH pharmacy rulebook 44/12 čl. 38 st. 1 with čl. 2 st. 2)

Formalized in MH-1245.

Law (40/10):
* čl. 50 st. 1 lists the 'obavezna dokumentacija' of a pharmacy: certificates, the narcotics book, the poisons book, the laboratory
  protocol, the record of strong magistral medicines, 'evidencija o nabavkama i o potrošnji lijekova'.
* čl. 50 st. 2: 'Izuzetno od stava 1. ovog člana, u depou apoteke se vodi samo evidencija o potrošnji lijekova.'
* čl. 47 st. 2 and 3, čl. 38 st. 2: a depot dispenses finished medicines except those with narcotics and psychotropic substances, and
  only a master of pharmacy does so. Nothing keeps prescription medicines out of a depot.

Rulebook (44/12, 23/13, 27/14, 36/19):
* čl. 2 st. 2: 'Izraz apoteka u smislu ovog pravilnika se upotrebljava za sve vrste organizacionih oblika iz stava 1. ovog člana, ukoliko
  ovim pravilnikom nije drugačije određeno.' St. 1 names 'apotekama zdravstvenim ustanovama … i njihovim ograncima i depoima'.
* čl. 38 st. 1: 'Apoteka je dužna voditi knjige evidencije: prometa opojnih droga, prometa otrova, laboratorijski dnevnik, knjige evidencije
  prometa, evidenciju izdavanih lijekova na ponovljiv recept i druge knjige u skladu sa posebnim propisima o apotekarskoj djelatnosti
  u skladu sa obimom svog rada.' No article of the rulebook provides otherwise for a depot.

The three doubts of MH-950, and how the module meets them.
* 'u skladu sa obimom svog rada'. Read here in the way most favourable to the rulebook: each book is owed only by a form that does the work
  the book records (`dispensesOnRepeat`). A depot that does dispense on repeat prescriptions still owes that book: the words fit the
  books to the work done, they do not free a form of organisation from a book on work it does.
* 'u skladu sa posebnim propisima o apotekarskoj djelatnosti'. It stands with 'i druge knjige', the books the list does not name. Read
  over the whole list it would tie every book to the law, and the depot would owe none but its own (`no_collision_if_tied_to_law`).
  That reading is not taken: the record on repeat prescriptions is not in the law's list for any pharmacy, so it would empty those words.
* The file for a depot (rulebook čl. 42b st. 2) asks for no proof of the books. The file for a branch (čl. 42a st. 2) does not either, and
  a branch plainly keeps them; what a request must enclose does not limit čl. 38.

Modelling choices.
* Only the repeat-prescription record is claimed. The 'knjige evidencije prometa' may be the material and financial records of 'pozitivni
  propisi' (law čl. 48 st. 1), and part of them is the consumption record itself.
* The consumption record and the repeat-prescription record are two records: the rulebook names the second beside the turnover books. A
  consumption record that also marked each repeat prescription would meet both rules in substance; the law does not ask for that.
* 'Samo' is read as a permission: nothing else has to be kept in the depot. The law does not forbid a further record, so both can be
  honoured by keeping it; the clash is that the rulebook demands what the law dispenses with.
* Priority: law above bylaw; *lex superior* names the norm to apply (`prevails`) and does not settle (`unsettled_of_rank_ne`). The rulebook's
  basis, law čl. 12 st. 4, gives no power to widen čl. 50. No clause yields.
-/

namespace BihLaw.Findings.Bih1674

open BihLaw

/-- Organisational forms of pharmacy activity (law čl. 3 st. 2; rulebook čl. 2 st. 1). -/
inductive Form where
  | institution
  | branch
  | depot
  | privatePractice
  | hospital
  deriving DecidableEq, Repr

/-- A pharmacy unit in operation. -/
structure Unit where
  form : Form
  /-- It dispenses medicines on repeat prescriptions ('na ponovljiv recept'). -/
  dispensesOnRepeat : Bool
  deriving DecidableEq, Repr

/-- Which of the two records the unit keeps. -/
structure Records where
  consumption : Bool
  repeatPrescriptions : Bool
  deriving DecidableEq, Repr

def rulebookSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o bližim uvjetima u pogledu prostora, opreme i kadra, kriterijima za osnivanje i obavljanje apotekarske djelatnosti u svim organizacionim oblicima, kao i načinu i postupku njihove verifikacije",
    gazette := "Službene novine Federacije BiH 44/12, 23/13, 27/14, 36/19", article }

/-- Law čl. 50 st. 2: 'Izuzetno od stava 1. ovog člana, u depou apoteke se vodi samo evidencija o potrošnji lijekova.'

Conditions encoded: a depot. Allowed: any keeping of records that includes the consumption record. In force 22. 7. 2010. -/
def onlyConsumption : Norm Unit Records :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o apotekarskoj djelatnosti",
                gazette := "Službene novine Federacije BiH 40/10", article := "čl. 50 st. 2" }
    enacted := 20100722
    scope := fun u => u.form = .depot
    deontic := .permission fun _ r => r.consumption = true }

/-- Rulebook čl. 38 st. 1 with čl. 2 st. 2 (quoted above).

Conditions encoded: a unit of any organisational form that dispenses on repeat prescriptions ('u skladu sa obimom svog rada').
Compliant: it keeps the record of them. In force 31. 5. 2012. -/
def repeatRecord : Norm Unit Records :=
  { source := rulebookSource "čl. 38 st. 1, čl. 2 st. 2"
    enacted := 20120531
    scope := fun u => u.dispensesOnRepeat = true
    deontic := .duty fun _ r => r.repeatPrescriptions = true }

/-- Witness: a depot in a village without a pharmacy, where a master of pharmacy dispenses a medicine for a chronic illness on a
repeat prescription. -/
def witness : Unit := { form := .depot, dispensesOnRepeat := true }

theorem law_applies : onlyConsumption.applies witness :=
  Norm.applies_of_no_exceptions rfl (show witness.form = .depot from rfl)

theorem rulebook_applies : repeatRecord.applies witness :=
  Norm.applies_of_no_exceptions rfl (show witness.dispensesOnRepeat = true from rfl)

/-- The depot keeps the consumption record and nothing else. The law's čl. 50 st. 2 lets it; the rulebook, for which a depot is an 'apoteka'
(čl. 2 st. 2), demands the record of medicines dispensed on repeat prescriptions too. A law and a bylaw, neither yields: genuine. -/
theorem conflict : GenuineConflict onlyConsumption repeatRecord :=
  ⟨witness,
    ⟨law_applies, rulebook_applies,
      ⟨true, false⟩, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply; this does not settle the collision. -/
theorem prevails : Prevails onlyConsumption repeatRecord witness :=
  (superior_beats_posterior (a := onlyConsumption) (b := repeatRecord) rfl (by decide) (fun h => h) (fun h => h)
    law_applies rulebook_applies).2

/-- Control: a depot that dispenses nothing on repeat prescriptions owes no such record. -/
theorem no_collision_without_repeat (u : Unit) (h : u.dispensesOnRepeat = false) : ¬ Collide onlyConsumption repeatRecord u :=
  fun ⟨_, ⟨hr, _⟩, _⟩ => Bool.noConfusion (h.symm.trans hr)

/-- Control: the law's exception is for depots only. -/
theorem no_collision_other_form (u : Unit) (h : u.form ≠ .depot) : ¬ Collide onlyConsumption repeatRecord u :=
  fun ⟨⟨hd, _⟩, _⟩ => h hd

/-- The reading not taken: the whole list of čl. 38 st. 1 is owed only as the pharmacy law orders it, so not in a depot. -/
def tiedToLaw : Norm Unit Records :=
  { repeatRecord with scope := fun u => u.dispensesOnRepeat = true ∧ u.form ≠ .depot }

/-- On that reading nothing collides. -/
theorem no_collision_if_tied_to_law (u : Unit) : ¬ Collide onlyConsumption tiedToLaw u :=
  fun ⟨⟨hd, _⟩, ⟨⟨_, hn⟩, _⟩, _⟩ => hn hd

end BihLaw.Findings.Bih1674
