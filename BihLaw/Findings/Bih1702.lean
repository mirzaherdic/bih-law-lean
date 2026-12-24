import BihLaw.Defects

/-!
# BIH-1702: the fine of the registrar or the official of the guardianship body who does not deliver the decision on a change of name (FBiH Zakon o ličnom imenu čl. 20 tač. 5), a decision that the cantonal ministry makes and delivers

Formalized in MH-1250. Zakon o ličnom imenu (Službene novine Federacije BiH 7/12).

* Čl. 20: 'Novčanom kaznom … bit će kažnjen za prekršaj matičar ili odgovorno lice organa starateljstva ako: … 5) odmah po
  pravomoćnosti rješenje o promjeni ličnog imena ne dostavi matičaru ili drugim organima iz člana 17. stav 1. ovog zakona.'
* Čl. 17 st. 1: 'Rješenje o promjeni ličnog imena dostavlja se odmah po pravomoćnosti matičaru koji vodi matične knjige za lice
  koje je izvršilo promjenu ličnog imena, matičaru koji vodi matične knjige u koje je upisana činjenica rođenja za dijete …,
  organu koji vodi evidencije o građanima … i drugim organima nadležnim za vođenje evidencija o građanima …'
* Čl. 15 st. 1: 'O zahtjevu za promjenu ličnog imena rješava kantonalno ministarstvo unutrašnjih poslova …' Čl. 17 st. 4 says of the same
  ministry 'koje je donijelo rješenje'.

**Who delivers.** Čl. 17 st. 1 names no subject. The body that made the decision is the one that has it when it becomes final, and the
registers law says so: 'Nadležni organ uprave ili drugi državni organ dužan je dostaviti odgovarajući akt (rješenje ili drugi akt) … nadležnom matičaru'
(Zakon o matičnim knjigama, 37/12, 80/14, čl. 48); its instruction (51/13 with amendments) speaks of acts that 'neposredno matičaru
dostave organi uprave ili drugi organi (sud) koji su donijeli te akte' (tač. 61) and lists čl. 48 among the matters of the cantonal
ministry (tač. 8). The registrar is a recipient in čl. 17 st. 1. The guardianship body has no part in this decision: its own decision under
čl. 13 st. 3 settles the parents' dispute and is enclosed with the request.

**The reading.** An item that fines an omission needs a breach of the duty in the article it cites, as in BIH-1632: liability for
a misdemeanour presupposes an unlawful act or omission, and an omission is committed when the offender 'bio dužan raditi'
(Zakon o prekršajima, 63/14, 19/25, čl. 2 st. 2, čl. 13). Every item of čl. 20 cites the provision it
sanctions (tač. 2 by a wrong paragraph: the time limit is in čl. 6 st. 6, not st. 4).
Not taken:
* that it is enough that the registrar did not deliver the decision, whether or not he had to (`live_on_words_alone`);
* that a registrar who receives the decision owes its delivery to the other bodies (`live_if_registrar_passes_on`). Čl. 17
  st. 1 lists all recipients side by side and asks for delivery to each 'odmah po pravomoćnosti', not on by one of them to the rest.

Modelling choices.
* A situation is a non-delivery of a final decision on a change of name: who did not deliver it, and to whom. That it was not delivered
  at once after it became final holds in every situation. Conduct: whether the person is fined.
* Persons are taken by the function in which they failed to deliver.
-/

namespace BihLaw.Findings.Bih1702

open BihLaw

/-- The persons the two articles could concern. -/
inductive Person where
  /-- 'matičar' -/
  | registrar
  /-- 'odgovorno lice organa starateljstva' -/
  | guardianshipOfficial
  /-- the responsible person in the cantonal ministry of the interior, which made the decision (čl. 15 st. 1) -/
  | ministryOfficial
  deriving DecidableEq, Repr

/-- The recipients of čl. 17 st. 1. -/
inductive Recipient where
  | registrar
  /-- 'organu koji vodi evidencije o građanima …' and 'drugim organima …' -/
  | otherBody
  deriving DecidableEq, Repr

/-- A final decision on a change of name was not delivered at once. -/
structure NonDelivery where
  person : Person
  recipient : Recipient
  deriving Repr

/-- Whom čl. 17 st. 1 obliges to deliver: the body that made the decision, to every recipient. -/
def owes : Person → Recipient → Prop
  | .ministryOfficial, _ => True
  | _, _ => False

/-- The persons čl. 20 names: 'matičar ili odgovorno lice organa starateljstva'. -/
def named (p : Person) : Prop := p = .registrar ∨ p = .guardianshipOfficial

/-- Čl. 20 tač. 5, with the persons fined and the duty behind the omission as parameters. Conditions encoded: the person is one the
article names; the decision was not delivered to the registrar or another body of čl. 17 st. 1 (every situation); the omission
breaches the duty of that paragraph. No exception is written elsewhere. Conduct: whether the person is fined. -/
def offence (fined : Person → Prop) (duty : Person → Recipient → Prop) : Norm NonDelivery Bool :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o ličnom imenu",
        gazette := "Službene novine Federacije BiH 7/12", article := "čl. 20 tač. 5" }
    enacted := 20120202
    scope := fun s => fined s.person ∧ duty s.person s.recipient
    deontic := .duty fun _ isFined => isFined = true }

/-- The item as written. -/
def item : Norm NonDelivery Bool := offence named owes

/-- Neither person the article names owes the delivery, so tač. 5 has no case. -/
theorem defect : DeadRule item := by
  intro ⟨_, _⟩ ⟨hn, ho⟩
  cases hn with
  | inl h => cases h; exact ho
  | inr h => cases h; exact ho

/-- The duty itself can be breached: by the ministry, which no item of čl. 20 names. -/
theorem repaired_live : ¬ DeadRule (offence (fun p => p = .ministryOfficial) owes) :=
  not_deadRule_of_scope (s := ⟨.ministryOfficial, .registrar⟩) ⟨rfl, trivial⟩

/-- Reading not taken: the words alone, without a duty behind the omission. The item then has cases. -/
theorem live_on_words_alone : ¬ DeadRule (offence named fun _ _ => True) :=
  not_deadRule_of_scope (s := ⟨.registrar, .otherBody⟩) ⟨Or.inl rfl, trivial⟩

/-- The duty under another reading not taken: the registrar who receives the decision also owes it to the other bodies. -/
def owesPassingOn : Person → Recipient → Prop
  | .ministryOfficial, _ => True
  | .registrar, .otherBody => True
  | _, _ => False

/-- Under that reading the item has cases, so the finding depends on who owes the delivery. -/
theorem live_if_registrar_passes_on : ¬ DeadRule (offence named owesPassingOn) :=
  not_deadRule_of_scope (s := ⟨.registrar, .otherBody⟩) ⟨Or.inl rfl, trivial⟩

end BihLaw.Findings.Bih1702
