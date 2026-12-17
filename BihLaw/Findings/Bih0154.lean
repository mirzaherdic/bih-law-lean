import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0154: who prescribes dental medical devices: a specialist (čl. 20 st. 2) vs the authorised doctor of dentistry (čl. 33 st. 1 tač. 2)

RS Правилник о условима и поступку за обезбјеђивање медицинских средстава (Službeni glasnik
Republike Srpske 14/25, 20/25 (ispravka), 28/26), with its Прилог 1 (the List, as replaced by 28/26
čl. 1). Rejected candidate, proved here (MH-458).

čl. 20 st. 2 says dental medical devices are prescribed by an authorised specialist ('овлашћени
доктор медицине специјалиста одговарајуће гране медицине'). čl. 33 st. 1 tač. 2 names the
authorised doctor of dentistry among those who propose and prescribe listed devices, and čl. 6 st. 2
leaves it to the List to say which specialty proposes each device. The List (part of the rulebook,
čl. 6 st. 1) names the doctor of dentistry, with no specialty, for one dental device: the total
acrylic denture (6050001), 'Доктор стоматологије, Специјалиста протетике' as proposer and 'ДА
(Доктор стоматологије)' in the prescribing column of the chosen doctor. So an authorised general
dentist who prescribes a total denture is allowed by čl. 33 st. 1 tač. 2 with the List and does what
čl. 20 st. 2 reserves for a specialist (`collide`). The permission is that of one device and one
kind of prescriber, a strict part of the dental devices čl. 20 st. 2 governs, in the same act: *lex
specialis* settles it for the List (`settled`). For every other dental device the List names
specialists only (orthodontists, prosthodontists, oral and maxillofacial surgeons), so čl. 33 st. 1
tač. 2 gives the general dentist nothing there and nothing collides.

Readings. 'доктор медицине специјалиста одговарајуће гране медицине' is read two ways
(`Reading`): literally, a specialist of medicine only; broadly, also a specialist of dentistry, as
čl. 35, 37 and 38 st. 1 write 'доктор медицине и/или доктор стоматологије специјалиста
одговарајуће гране медицине' and as the List reads čl. 20 (it names dental specialists for the
devices it cites to 'Члан 20.'). The collision and its settlement hold on both readings.

Modelling choices, applied to both norms alike: the situation type has only orders by an authorised
doctor (čl. 5 st. 1: employed in a contracted institution, holding the Fund's prescribing code; both
articles say 'овлашћени') for a device in the List, issued under the List of 28/26 (orders from
11. 4. 2026; 28/26 čl. 8 keeps the List of 14/25, not read, for earlier orders). Devices are the
total acrylic denture, another dental device of čl. 20 st. 1, or a non-dental device; prescribers
are a doctor of dentistry with no specialty, a specialist of dentistry, a specialist of medicine, or
a chosen doctor of family medicine or paediatrics.
-/

namespace BihLaw.Findings.Bih0154

/-- The device an order (Налог) is for. All are in the List. -/
inductive Device where
  /-- 6050001 'Покретне протезе – тоталне од акрилата' (List group 5.1). -/
  | totalDenture
  /-- Any other dental medical device of čl. 20 st. 1 (orthodontic appliances, dental
  replacements for anomalies, splints, obturators; List group 5). -/
  | otherDental
  /-- A listed device that is not dental. -/
  | nonDental
  deriving DecidableEq, Repr

/-- The authorised doctor who issues the order. -/
inductive Prescriber where
  /-- A doctor of dentistry with no specialty ('доктор стоматологије'). -/
  | dentist
  /-- A specialist of dentistry (prosthodontist, orthodontist, oral surgeon). -/
  | dentalSpecialist
  /-- A specialist of medicine ('доктор медицине специјалиста'). -/
  | medicalSpecialist
  /-- A chosen doctor of family medicine or paediatrics (čl. 33 st. 1 tač. 1). -/
  | familyDoctor
  deriving DecidableEq, Repr

/-- An order by an authorised doctor for a listed device. -/
structure Order where
  device : Device
  prescriber : Prescriber
  deriving Repr

/-- The two readings of 'доктор медицине специјалиста одговарајуће гране медицине' in čl. 20 st. 2. -/
inductive Reading where
  /-- A specialist of medicine only. -/
  | literal
  /-- A specialist of medicine or of dentistry (čl. 35, 37, 38 st. 1; the List). -/
  | broad
  deriving DecidableEq, Repr

/-- Whether the prescriber is the specialist čl. 20 st. 2 names, on a reading. -/
def Reading.specialist : Reading → Prescriber → Bool
  | .literal, p => p == .medicalSpecialist
  | .broad, p => p == .medicalSpecialist || p == .dentalSpecialist

def Order.dental (o : Order) : Bool := o.device != .nonDental

/-- The doctor is a doctor of dentistry, with or without a specialty. -/
def Order.byDoctorOfDentistry (o : Order) : Bool :=
  o.prescriber == .dentist || o.prescriber == .dentalSpecialist

def source (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о условима и поступку за обезбјеђивање медицинских средстава",
    gazette := "Službeni glasnik Republike Srpske 14/25, 20/25 (ispravka), 28/26", article }

/-- čl. 20 st. 1: "Дентална медицинска средства обухватају: покретну зубну протезу, ортодонтске
апарате, денталне надокнаде код урођених или стечених аномалија, сплинтове и оптураторе." St. 2:
"Медицинска средства из става 1. овог члана прописује овлашћени доктор медицине специјалиста
одговарајуће гране медицине у складу са медицинским индикацијама из Листе."

Conditions encoded: the order is for a dental device of st. 1. Compliant: the order is issued
(`true`) only by the specialist st. 2 names, on the reading. Read as reserving the prescription to
that specialist. The medical indications of the List are met in every situation of the type and are
left out of both norms. -/
def specialistOnly (r : Reading) : Norm Order Bool :=
  { source := source "čl. 20 st. 2"
    scope := fun o => o.dental = true
    deontic := .duty fun o issued => issued = true → r.specialist o.prescriber = true }

/-- čl. 33 st. 1: "Предлагање и прописивање набавке/поправке медицинског средства наведеног у
Листи обавља овлашћени доктор медицине или доктор стоматологије уговорне здравствене установе, и
то: … 2) овлашћени доктор стоматологије, …"; čl. 6 st. 2: the List gives for each device the
'специјалност доктора медицине или доктора стоматологије који предлаже обезбјеђивање медицинског
средства'; Прилог 1, row 6050001: "Покретне протезе – тоталне од акрилата | Доктор стоматологије,
Специјалиста протетике | ДА (Доктор стоматологије) | ДА", the last two cells in the columns
'Изабр. др породичне мед./педијатар' and 'Доктор специјалиста' of 'Надлежност за прописивање или
одобравање мед. средства'.

Conditions encoded: the order is for the total acrylic denture and the authorised doctor is a doctor
of dentistry (the List names the doctor of dentistry and the specialist of prosthetics). Allows:
issuing the order. -/
def dentistTotalDenture : Norm Order Bool :=
  { source := source "čl. 33 st. 1 tač. 2 with čl. 6 st. 2 and Prilog 1 (6050001)"
    scope := fun o => o.device = .totalDenture ∧ o.byDoctorOfDentistry = true
    deontic := .permission fun _ issued => issued = true }

/-- Witness: an authorised doctor of dentistry with no specialty, employed in a contracted
institution, issues an order for a total acrylic denture for a fully edentulous insured person over
65. The List allows it; čl. 20 st. 2 reserves dental devices to a specialist, on either reading. -/
def witness : Order := ⟨.totalDenture, .dentist⟩

theorem collide (r : Reading) : Collide dentistTotalDenture (specialistOnly r) witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl rfl,
    true, rfl, fun h => by cases r <;> exact absurd (h rfl) (by decide)⟩

/-- The permission's conditions are a strict part of čl. 20 st. 2's (an orthodontic appliance
ordered by anyone falls under čl. 20 st. 2 only); same act, rank and legal order; neither article
has a clause on priority. *Lex specialis* settles the collision for the List, on both readings. The
rejection of BIH-0154, proved. -/
theorem settled (r : Reading) : Settled dentistTotalDenture (specialistOnly r) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun o h => by
        show o.dental = true
        unfold Order.dental; rw [h.1]; rfl,
      ⟨⟨.otherDental, .dentist⟩, rfl, fun h => by cases h.1⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine (r : Reading) : ∀ o, ¬ GenuineConflictAt dentistTotalDenture (specialistOnly r) o :=
  fun _ => not_genuine_of_settled (.inl (settled r))

end BihLaw.Findings.Bih0154
