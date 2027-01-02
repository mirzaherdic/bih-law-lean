import BihLaw.Defeasible

/-!
# BIH-4168: who enters the psychologist's finding in the card of a user of a mental health centre

Formalized in MH-3668.

* FBiH Zakon o evidencijama u oblasti zdravstva (37/12) čl. 43 st. 3: 'Podatke u zdravstveni karton unosi isključivo ovlašteni doktor medicine.' St. 4: the article also applies to the dental card, 'koji popunjava ovlašteni
  doktor stomatologije'.
* Pravilnik o obliku i sadržaju osnovne medicinske dokumentacije (61/18, 72/22) čl. 4 st. 1 tač. a podtač. 8 lists the 'karton korisnika centra za mentalno zdravlje' as a kind of 'zdravstveni karton pacijenta'; st. 2: its content is laid
  down in Prilog 1, a part of the rulebook. Prilog 1, in that card: 'OPSERVACIJA SOCIJALNOG RADNIKA (UPISUJE SOCIJALNI RADNIK)', 'PSIHOLOŠKI NALAZ Nalaz i mišljenje (UPISUJE PSIHOLOG)', 'Sestrinski nalaz i mišljenje (UPISUJE MEDICINSKA
  SESTRA)', 'Opis i ishod (UPISUJE RADNI/OKUPACIONI TERAPEUT)'.

**Are the fields entries in the card? The reading adopted is yes.** Prilog 1 lays down what the card contains, prints the four fields inside it after field 31, and uses 'upisuje', the word of čl. 7 st. 1 of the law ('upisivanjem podataka u osnovnu
medicinsku dokumentaciju (individualni karton, …)'). Against it: čl. 39 st. 1 tač. d of the law speaks of 'nalazi, … mišljenja i druga dokumenta', which may be papers put into a card. Then nothing collides (`no_collision_if_enclosed_papers`).

**Čl. 7 st. 2 and čl. 41 of the law do not lift the limit.** Čl. 7 st. 2 lets health workers, associates and others enter data in medical documentation of every kind; čl. 41 has each sign and answer for what they enter. Čl. 43 st. 3 is the rule for one kind, with
'isključivo', and prevails within the law (`card_rule_prevails_within_the_law`). The other rules keep their field: the other documents of čl. 42, such as the nursing cards kept by nurses (čl. 52).

**Is it the card of čl. 43?** The rulebook says so, and the centre is a part of the 'dom zdravlja' (46/10 čl. 88 st. 4), so of the primary level at which čl. 43 st. 1 opens the card. If it were another document, nothing would collide (`no_collision_if_other_document`).

**Priority.** A bylaw against its law: nothing reconciles them, and the later and narrower bylaw does not prevail.
-/

namespace BihLaw.Findings.Bih4168

open BihLaw

/-- Who writes in the card. -/
inductive Writer where
  | authorisedDoctor
  | psychologist
  | socialWorker
  | nurse
  | occupationalTherapist
  deriving DecidableEq, Repr

inductive Document where
  /-- rulebook čl. 4 st. 1 tač. a podtač. 8 -/
  | mentalHealthCentreCard
  /-- the other health cards of tač. a, without the dental one -/
  | otherHealthCard
  /-- dental card (law čl. 43 st. 4) -/
  | dentalCard
  /-- the other documents of law čl. 42, such as a nursing card -/
  | otherDocument
  deriving DecidableEq, Repr

/-- A piece of data to be written down. -/
structure Entry where
  document : Document
  /-- The field is one of the four for which Prilog 1 names the writer, and this is the writer; `none`: another field. -/
  namedWriter : Option Writer
  deriving Repr

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o evidencijama u oblasti zdravstva", gazette := "Službene novine Federacije BiH 37/12", article := article }

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o obliku i sadržaju osnovne medicinske dokumentacije", gazette := "Službene novine Federacije BiH 61/18, 72/22", article := article }

/-- Law čl. 43 st. 3 (quoted above). Condition: data entered in a health card; the dental card has its own rule in st. 4. `more` holds what a further reading adds. -/
def onlyDoctor (more : List (Exception Entry)) : Norm Entry Writer :=
  { source := law "čl. 43 st. 3"
    enacted := 20120511
    scope := fun e => e.document = .mentalHealthCentreCard ∨ e.document = .otherHealthCard
    exceptions := more
    deontic := .duty fun _ w => w = .authorisedDoctor }

/-- Rulebook čl. 4 st. 1 tač. a podtač. 8, st. 2 and Prilog 1 (quoted above). Condition: a field of the card of a mental health centre for which Prilog 1 names the writer. -/
def namedWriterEnters : Norm Entry Writer :=
  { source := rulebook "Prilog 1"
    enacted := 20180811
    scope := fun e => e.document = .mentalHealthCentreCard ∧ e.namedWriter.isSome
    deontic := .duty fun e w => e.namedWriter = some w }

/-- Witness: a psychologist of a mental health centre has tested a user, and the finding is to be written in the field 'PSIHOLOŠKI NALAZ' of the user's card. -/
def witness : Entry := { document := .mentalHealthCentreCard, namedWriter := some .psychologist }

/-- The rulebook has the psychologist write the finding in the card; the law lets only the authorised doctor of medicine enter data there. -/
theorem conflict : GenuineConflict (onlyDoctor []) namedWriterEnters := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by simp [onlyDoctor, namedWriterEnters, law, rulebook]) (fun h => h) (fun h => h)⟩
  intro w hw
  have h1 : w = .authorisedDoctor := hw.1
  have h2 : some Writer.psychologist = some w := hw.2
  subst h1
  exact Writer.noConfusion (Option.some.inj h2)

/-- The same holds for each of the four fields: whenever the named writer is not the doctor, the two collide. -/
theorem collide_in_every_field (w : Writer) (hw : w ≠ .authorisedDoctor) :
    Collide (onlyDoctor []) namedWriterEnters { document := .mentalHealthCentreCard, namedWriter := some w } := by
  refine ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, fun c hc => ?_⟩
  have h1 : c = .authorisedDoctor := hc.1
  have h2 : some w = some c := hc.2
  exact hw ((Option.some.inj h2).trans h1)

/-! ## The general rule of the law -/

/-- Law čl. 7 st. 2: 'Vođenje medicinske dokumentacije i unos podataka u medicinsku dokumentaciju isključivo obavljaju zdravstveni radnici, zdravstveni saradnici kao i druga fizička lica koja u okviru svoje djelatnosti obavljaju poslove iz oblasti
zdravstva'. Read as leave for each of them to enter data in every document. -/
def anyHealthWorker : Norm Entry Writer :=
  { source := law "čl. 7 st. 2"
    enacted := 20120511
    scope := fun _ => True
    deontic := .permission fun _ _ => True }

/-- Control: within the law the rule on the health card is the narrower one and prevails. -/
theorem card_rule_prevails_within_the_law : Settled (onlyDoctor []) anyHealthWorker :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { document := .otherDocument, namedWriter := none }, trivial, fun h => by rcases h with h | h <;> exact Document.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## The readings not taken -/

/-- The findings are papers put into the card, no data entered in it. -/
def enclosedPapers : Exception Entry := { source := law "čl. 39 st. 1 tač. d", holds := fun e => e.namedWriter.isSome }

/-- Control: if the four fields are papers enclosed with the card, nothing collides. -/
theorem no_collision_if_enclosed_papers (e : Entry) : ¬ Collide (onlyDoctor [enclosedPapers]) namedWriterEnters e :=
  fun h => not_collide_of_defeated_left ⟨enclosedPapers, by simp [onlyDoctor], h.2.1.1.2⟩ h

/-- The card of a mental health centre is not the card of čl. 43. -/
def otherCard : Exception Entry := { source := law "čl. 43 st. 1", holds := fun e => e.document = .mentalHealthCentreCard }

/-- Control: if it is another document, nothing collides. -/
theorem no_collision_if_other_document (e : Entry) : ¬ Collide (onlyDoctor [otherCard]) namedWriterEnters e :=
  fun h => not_collide_of_defeated_left ⟨otherCard, by simp [onlyDoctor], h.2.1.1.1⟩ h

end BihLaw.Findings.Bih4168
