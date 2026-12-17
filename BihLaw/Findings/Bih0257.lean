import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0257: who prescribes the specialist rows of group 7: the doctor in the family medicine team (čl. 22 st. 2) vs the specialist (the List)

RS Правилник о условима и поступку за обезбјеђивање медицинских средстава (Službeni glasnik
Republike Srpske 14/25, 20/25 (ispravka), 28/26), with its Прилог 1 (the List, as replaced by 28/26
čl. 1). Rejected candidate, proved here (MH-468).

čl. 22 st. 2 says the devices of group 7 ('друга медицинска средства', čl. 22 st. 1) are prescribed
to the insured person by the authorised doctor in the family medicine team on the proposal of a
specialist. The List (part of the rulebook, čl. 6 st. 1; čl. 6 st. 2 and čl. 41 st. 2 make it state
who proposes and the 'начин одобравања') agrees for most of group 7, where only the column 'Изабр.
др породичне мед./педијатар' of 'Надлежност за прописивање или одобравање мед. средства' is 'ДА'.
In sixteen rows only the column 'Доктор специјалиста' is 'ДА': 7.3.1–7.3.9 (respiratory devices,
čl. 25), 7.4.2–7.4.4 and 7.4.10–7.4.11 (insulin-pump supplies and glucose sensors, čl. 26) and
7.6.8 (the epidermolysis bullosa set, čl. 28 st. 1). čl. 33 st. 1 tač. 3 and 4 name the authorised
specialist and the consilium of three specialists among those who prescribe listed devices. Read as
a rule of who prescribes, such a row allows the specialist to issue the order (Налог) himself,
which čl. 22 st. 2 reserves to the doctor in the family medicine team (`collide`).

The row's permission covers one device and one kind of prescriber, a strict part of what čl. 22
st. 2 governs (every device of group 7, whoever orders it), in the same act and rank, and neither
provision has a clause on priority: *lex specialis* settles the collision for the List
(`settled`), as for row 6050001 against čl. 20 st. 2 (BIH-0154, `Bih0154.settled`). čl. 25 st. 2,
čl. 26 st. 2 and čl. 28 st. 2, each narrower than čl. 22 st. 2, point the same way: these devices
'прописују се и одобравају' according to the indications and 'условима из Листе'. If the
competence columns are read instead as recording only who approves, the List allows nothing and
nothing collides. On either reading there is no defect.

Modelling choices, applied to both norms alike: the situation type has only orders by an authorised
doctor (čl. 5 st. 1) for a device in the List, issued under the List of 28/26 (orders from
11. 4. 2026; 28/26 čl. 8 keeps the List of 14/25, not read, for earlier orders), on the proposal of
the specialist the List names for the device, the List's medical indications met. Devices are a
device of one of the sixteen specialist rows, another device of group 7, or a device outside group
7; prescribers are the authorised doctor in the family medicine team (or the chosen paediatrician,
čl. 33 st. 1 tač. 1) or the specialist (or consilium) the row names (čl. 33 st. 1 tač. 3, 4).
-/

namespace BihLaw.Findings.Bih0257

/-- The device an order (Налог) is for. All are in the List. -/
inductive Device where
  /-- A device of a row of group 7 where only 'Доктор специјалиста' is 'ДА': 7.3.1–7.3.9,
  7.4.2–7.4.4, 7.4.10–7.4.11, 7.6.8 (e.g. 7.3.3, 6020214 'Ендотрахеална канила (метална)'). -/
  | specialistRow
  /-- Another device of group 7 (čl. 22 st. 1), whose row gives competence to the chosen doctor. -/
  | otherGroup7
  /-- A listed device outside group 7 (orthopaedic, optical, hearing, dental, …). -/
  | outsideGroup7
  deriving DecidableEq, Repr

/-- The authorised doctor who issues the order. -/
inductive Prescriber where
  /-- The authorised doctor in the family medicine team, or the chosen paediatrician
  (čl. 22 st. 2; čl. 33 st. 1 tač. 1). -/
  | familyDoctor
  /-- The specialist, or the consilium of specialists, the List's row names
  (čl. 33 st. 1 tač. 3, 4). -/
  | specialist
  deriving DecidableEq, Repr

/-- An order by an authorised doctor for a listed device, on the specialist's proposal. -/
structure Order where
  device : Device
  prescriber : Prescriber
  deriving Repr

def Order.group7 (o : Order) : Bool := o.device != .outsideGroup7

def source (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о условима и поступку за обезбјеђивање медицинских средстава",
    gazette := "Službeni glasnik Republike Srpske 14/25, 20/25 (ispravka), 28/26", article }

/-- čl. 22 st. 1: "Друга медицинска средстава обухватају сљедеће врсте медицинских средстава:
1) гастроинтестинална медицинска средства, 2) медицинска средства за урогенитални систем и
инконтиненцију, 3) медицинска средства за респираторни систем, 4) медицинска средства код
дијабетеса, 5) естетска медицинска средства и 6) остала медицинска средства." St. 2:
"Медицинска средства из става 1. овог члана осигураном лицу прописује овлашћени доктор у тиму
породичне медицине на основу приједлога специјалиста одговарајуће гране медицине, а у складу са
медицинским индикацијама из Листе."

Conditions encoded: the order is for a device of group 7 (st. 1). The specialist's proposal and the
List's indications are met in every situation of the type. Compliant: the order is issued (`true`)
only by the doctor in the family medicine team. Read, as MH-448 read it, as fixing who prescribes. -/
def familyDoctorOnly : Norm Order Bool :=
  { source := source "čl. 22 st. 2"
    scope := fun o => o.group7 = true
    deontic := .duty fun o issued => issued = true → o.prescriber = .familyDoctor }

/-- čl. 33 st. 1: "Предлагање и прописивање набавке/поправке медицинског средства наведеног у
Листи обавља овлашћени доктор медицине или доктор стоматологије уговорне здравствене установе, и
то: … 3) овлашћени доктор медицине специјалиста одговарајуће гране медицине, 4) конзилијум који
чине три доктора медицине специјалисте одговарајуће гране медицине …"; čl. 25 st. 2: "Медицинска
средства за респираторни систем прописују се и одобравају осигураном лицу према медицинској
индикацији и условима из Листе." (likewise čl. 26 st. 2, čl. 28 st. 2); Прилог 1, row 7.3.3:
"3. | 6020214 | Ендотрахеална канила (метална) | Специјалиста оториноларинголог |  | ДА | ДА",
the cells after the proposer being 'Изабр. др породичне мед./педијатар' (empty), 'Доктор
специјалиста' and 'Рјешење Фонда'; the other fifteen rows read alike (7.3.6 and 7.3.7 with 'НЕ' in
'Рјешење Фонда').

Conditions encoded: the order is for a device of a specialist row and is issued by the specialist
the row names. Allows: issuing the order. Read as a rule of who prescribes. -/
def listSpecialist : Norm Order Bool :=
  { source := source "Prilog 1 (7.3.1–7.3.9, 7.4.2–7.4.4, 7.4.10–7.4.11, 7.6.8) with čl. 33 st. 1 tač. 3, 4"
    scope := fun o => o.device = .specialistRow ∧ o.prescriber = .specialist
    deontic := .permission fun _ issued => issued = true }

/-- Witness: an adult with a permanent tracheostomy, registered with a family medicine team; an
authorised otorhinolaryngologist of a contracted institution finds the metal endotracheal cannula
6020214 indicated and issues the order himself. Row 7.3.3 allows it; čl. 22 st. 2 reserves the
order to the doctor in the family medicine team. -/
def witness : Order := ⟨.specialistRow, .specialist⟩

theorem collide : Collide listSpecialist familyDoctorOnly witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl rfl,
    true, rfl, fun h => absurd (h rfl) (by decide)⟩

/-- The rows' permission has conditions strictly narrower than čl. 22 st. 2's (a stoma bag ordered
by the family doctor falls under čl. 22 st. 2 only); same act, rank and legal order; neither has a
clause on priority. *Lex specialis* settles the collision for the List. The rejection of
BIH-0257, proved. -/
theorem settled : Settled listSpecialist familyDoctorOnly :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun o h => by
        show o.group7 = true
        unfold Order.group7; rw [h.1]; rfl,
      ⟨⟨.otherGroup7, .familyDoctor⟩, rfl, fun h => by cases h.1⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ∀ o, ¬ GenuineConflictAt listSpecialist familyDoctorOnly o :=
  fun _ => not_genuine_of_settled (.inl settled)

/-- For the other devices of group 7 the List gives the specialist nothing: the permission does
not reach them, so nothing collides there. -/
theorem no_collision_outside_rows (o : Order) (h : o.device ≠ .specialistRow) :
    ¬ Collide listSpecialist familyDoctorOnly o :=
  fun hc => h hc.1.1.1

end BihLaw.Findings.Bih0257
