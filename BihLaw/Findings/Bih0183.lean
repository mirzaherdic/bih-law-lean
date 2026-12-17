import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0183: a new medicine of exceptional importance on a Fund commission's proposal on every list, the List of prescription medicines included (rulebook čl. 4 st. 3, 98/26) vs only on the lists of ZZO čl. 38 st. 1 t. 2–4 (ZZO čl. 40 st. 1, 3, 67/26)

Zakon o obaveznom zdravstvenom osiguranju (RS; Službeni glasnik Republike Srpske 93/22, 132/22, 67/26; not an
official consolidated text, the corpus's consolidation; čl. 40 st. 3 as replaced by 67/26, in force in July 2026)
and the Правилник о поступку стављања, промјени статуса или брисању лијекова са листе лијекова и програма лијекова
(Službeni glasnik Republike Srpske 44/23, 98/26; čl. 4 as replaced by 98/26 čl. 1, in force in October 2026), adopted
by the Fund's Management Board with the Minister's consent under ZZO čl. 39 st. 4 (its preamble). Formalized in
MH-443.

The law. The lists are four (čl. 38 st. 1 t. 1–4: prescription medicines; family medicine clinics and health
centres; hospital care; cytotoxic, biological and accompanying medicines). 'Prijedlog za stavljanje novog lijeka na
liste lijekova iz člana 38. ovog Zakona Fondu može podnijeti nosilac dozvole za stavljanje lijeka u promet'
(čl. 40 st. 1). 'Izuzetno od stava 1. ovog člana u slučajevima kada ne postoji lijek koji ima dozvolu za stavljanje
lijeka u promet, a kada je neophodan zbog zaštite zdravlja stanovništva, prijedlog … može podnijeti nadležna
zdravstvena ustanova' (st. 2). 'Izuzetno od stava 1. ovog člana, novi lijek koji je od izuzetnog značaja za zdravlje
stanovništva može se staviti na liste lijekova iz člana 38. stav 1. t. 2), 3) i 4) ovog zakona na posebno obrazložen
prijedlog nadležne zdravstvene ustanove ili stručne komisije za lijekove …' (st. 3). Before 67/26, st. 3 dealt only
with proposals to change a medicine's status; 67/26 wrote the exception with its three lists.

The rulebook. 'Изузетно од става 1. овог члана, нови лијек који је од изузетног значаја за здравље становништва може
се ставити на листе лијекова на посебно образложен приједлог стручних комисија Фонда' (čl. 4 st. 3), where 'листа
лијекова' is defined as all four lists, the List of prescription medicines first (čl. 1).

Modelling choices.
* Situation: a decision of the Management Board on putting a new medicine on one of the four lists (ZZO čl. 39 st. 3,
  rulebook čl. 19 st. 2): the list, who proposed, whether a medicine with a marketing authorisation exists, whether
  the proposal is specially reasoned.
* Conduct: whether the Board puts the medicine on the list.
* The law norm is čl. 40 st. 1–3 read *a contrario*: a new medicine is put on a list only on a proposal st. 1, 2 or 3
  admits. Two exceptions worded 'Izuzetno od stava 1.' would be pointless if st. 1 did not limit who may propose;
  st. 3 names its three lists after 67/26 wrote it so. This is a reading, put in the citation.
* 'od izuzetnog značaja za zdravlje stanovništva' and 'neophodan zbog zaštite zdravlja stanovništva' are open terms
  the Board decides (`OpenTerm`). The collision needs only the rulebook's, as a hypothesis: on the List of
  prescription medicines the law's st. 3 admits no commission proposal whatever the Board decides.
* No priority clause: čl. 39 st. 4 empowers the rulebook to set the procedure ('postupak'), not to add lists to
  st. 3, and neither text yields to the other.
-/

namespace BihLaw.Findings.Bih0183

/-- The four lists of medicines (ZZO čl. 38 st. 1 t. 1–4; rulebook čl. 1). -/
inductive MedList where
  | prescription
  | familyMedicine
  | hospital
  | cytotoxic
  deriving Repr, DecidableEq

/-- Who proposed putting the new medicine on the list. -/
inductive Proposer where
  /-- The marketing authorisation holder (čl. 40 st. 1). -/
  | holder
  /-- The competent health institution (čl. 40 st. 2, 3). -/
  | institution
  /-- An expert commission for medicines of the Fund (ZZO čl. 38 st. 5, čl. 40 st. 3; rulebook čl. 4 st. 3). -/
  | commission
  deriving Repr, DecidableEq

/-- A decision of the Management Board on putting a new medicine on a list. -/
structure Listing where
  list : MedList
  proposer : Proposer
  /-- A medicine with a marketing authorisation exists (čl. 40 st. 2 asks that none exists). -/
  authorisedMedicineExists : Bool
  /-- The proposal is specially reasoned ('posebno obrazložen', 'посебно образложен'). -/
  speciallyReasoned : Bool
  deriving Repr

def zzoSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку стављања, промјени статуса или брисању лијекова са листе лијекова и програма лијекова",
    gazette := "Službeni glasnik Republike Srpske 44/23, 98/26", article }

/-- ZZO čl. 40 st. 2: 'neophodan zbog zaštite zdravlja stanovništva'. -/
def necessaryLaw : OpenTerm Listing :=
  { term := "kada je neophodan zbog zaštite zdravlja stanovništva"
    source := zzoSource "čl. 40 st. 2"
    decidedBy := "the Fund's Management Board, with the Minister's consent, after the expert commission's opinion (ZZO čl. 39 st. 3)"
    why := "the law gives no criteria" }

/-- ZZO čl. 40 st. 3: 'od izuzetnog značaja za zdravlje stanovništva'. -/
def exceptionalLaw : OpenTerm Listing :=
  { term := "od izuzetnog značaja za zdravlje stanovništva"
    source := zzoSource "čl. 40 st. 3"
    decidedBy := "the Fund's Management Board, with the Minister's consent, after the expert commission's opinion (ZZO čl. 39 st. 3)"
    why := "the law gives no criteria" }

/-- Rulebook čl. 4 st. 3: 'од изузетног значаја за здравље становништва'. -/
def exceptionalRulebook : OpenTerm Listing :=
  { term := "од изузетног значаја за здравље становништва"
    source := rulebookSource "čl. 4 st. 3"
    decidedBy := "the Fund's Management Board, with the Minister's consent, after the expert commission's opinion (rulebook čl. 19 st. 2)"
    why := "the rulebook gives no criteria" }

/-- The proposals ZZO čl. 40 st. 1–3 admit for a new medicine. -/
def admissibleByLaw (l : Listing) : Prop :=
  l.proposer = .holder ∨
    (l.proposer = .institution ∧ l.authorisedMedicineExists = false ∧ necessaryLaw.Holds l) ∨
    ((l.proposer = .institution ∨ l.proposer = .commission) ∧ l.list ≠ .prescription ∧
      exceptionalLaw.Holds l ∧ l.speciallyReasoned = true)

/-- ZZO čl. 40 st. 1–3, read *a contrario*: "Prijedlog za stavljanje novog lijeka na liste lijekova iz člana 38.
ovog Zakona Fondu može podnijeti nosilac dozvole za stavljanje lijeka u promet" (st. 1); "Izuzetno od stava 1. …
kada ne postoji lijek koji ima dozvolu …, a kada je neophodan zbog zaštite zdravlja stanovništva, … može podnijeti
nadležna zdravstvena ustanova" (st. 2); "Izuzetno od stava 1. ovog člana, novi lijek koji je od izuzetnog značaja za
zdravlje stanovništva može se staviti na liste lijekova iz člana 38. stav 1. t. 2), 3) i 4) ovog zakona na posebno
obrazložen prijedlog nadležne zdravstvene ustanove ili stručne komisije za lijekove" (st. 3).

Conditions encoded: a decision on putting a new medicine on a list of čl. 38 st. 1 (every such decision).
Compliant: the medicine is put on the list only on a proposal st. 1, 2 or 3 admits. -/
def lawOnlyAdmitted : Norm Listing Bool :=
  { source := zzoSource "čl. 40 st. 1–3 (a contrario)"
    scope := fun _ => True
    deontic := .duty fun l puts => puts = true → admissibleByLaw l }

/-- Rulebook čl. 4 st. 3: "Изузетно од става 1. овог члана, нови лијек који је од изузетног значаја за здравље
становништва може се ставити на листе лијекова на посебно образложен приједлог стручних комисија Фонда.", with
čl. 1 ("… Листе лијекова који се издају на рецепт, Листе лијекова за амбуланте породичне медицине и домове
здравља, Листе лијекова који се примјењују у болничкој здравственој заштити и Листе цитотоксичних, биолошких и
пратећих лијекова (у даљем тексту: листа лијекова) …").

Conditions encoded: a new medicine of exceptional importance for public health, a specially reasoned proposal of
the Fund's expert commission, any of the four lists. Allows: putting the medicine on the list. -/
def rulebookAllows : Norm Listing Bool :=
  { source := rulebookSource "čl. 4 st. 3, čl. 1"
    scope := fun l => l.proposer = .commission ∧ exceptionalRulebook.Holds l ∧ l.speciallyReasoned = true
    deontic := .permission fun _ puts => puts = true }

/-- Witness: a new medicine dispensed on prescription, with a marketing authorisation; its holder has made no
proposal; the Fund's expert commission for the List of prescription medicines proposes it, with special reasons, as
a medicine of exceptional importance for public health. -/
def witness : Listing :=
  { list := .prescription, proposer := .commission, authorisedMedicineExists := true, speciallyReasoned := true }

/-- On the List of prescription medicines the law admits no commission proposal, whatever the Board decides on the
open terms. -/
theorem not_admissible : ¬ admissibleByLaw witness := by
  intro h
  rcases h with h | ⟨h, _⟩ | ⟨_, h, _⟩
  · exact Proposer.noConfusion h
  · exact Proposer.noConfusion h
  · exact h rfl

theorem collide (h : exceptionalRulebook.Holds witness) : Collide rulebookAllows lawOnlyAdmitted witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    true, rfl, fun hd => not_admissible (hd rfl)⟩

/-- On the three lists of st. 3 the commission's reasoned proposal is admitted by the law too (where the Board
determines the medicine's exceptional importance under both acts), so nothing collides there. -/
theorem no_collision_other_lists (l : Listing) (hl : l.list ≠ .prescription) (hc : l.proposer = .commission)
    (hr : l.speciallyReasoned = true) (he : exceptionalLaw.Holds l) :
    ¬ Collide rulebookAllows lawOnlyAdmitted l := by
  intro ⟨_, _, puts, _, hn⟩
  exact hn fun _ => Or.inr (Or.inr ⟨Or.inr hc, hl, he, hr⟩)

/-- The witness in words: the Fund's expert commission proposes, with special reasons, a new prescription medicine
of exceptional importance for the List of prescription medicines, without a proposal of the marketing authorisation
holder. Rulebook čl. 4 st. 3 allows the Board to put it on any list, that one included. ZZO čl. 40 st. 3 allows the
commission's route only for the lists of čl. 38 st. 1 t. 2–4, and st. 1–2 admit no other proposal for this medicine.
Putting it on the List honours the rulebook and breaks the law. The rulebook is a bylaw of the law, neither yields to
the other, and specialis and posterior do not reach across ranks: the collision is genuine (if the Board determines
the medicine's exceptional importance). -/
theorem conflict (h : exceptionalRulebook.Holds witness) : GenuineConflict rulebookAllows lawOnlyAdmitted :=
  ⟨witness, collide h, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (l : Listing) (ha : lawOnlyAdmitted.applies l) (hb : rulebookAllows.applies l) :
    Prevails lawOnlyAdmitted rulebookAllows l :=
  (superior_beats_posterior (a := lawOnlyAdmitted) (b := rulebookAllows) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0183
