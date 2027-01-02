import BihLaw.Defeasible

/-!
# BIH-2305: receipt stamp in Zapadnohercegovački kanton: a field for values (Pravilnik o uredskom poslovanju čl. 51 st. 5 tač. g, čl. 44 st. 1) vs form 12, which has none (čl. 52 st. 2, čl. 99 st. 1)

Proved in MH-2145. Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj (Narodne novine Županije Zapadnohercegovačke 1/21).

**The situation is the making of the stamp, not the single document.** The rulebook knows one receipt stamp ('prijamni štambilj'), made once by a decision of the
head (čl. 52 st. 1) and put on every document received (čl. 51 st. 1). Its fields are fixed when it is made: they cannot be there for a document with money and
missing on the next. Čl. 51 st. 5 lists the fields of that stamp, form 12 prints them, so both speak of the same thing and neither is the narrower rule. This is an
inference from the articles; the reading by document is `settled_if_read_by_document`.

**Čl. 99 st. 1 reaches the stamp.** A stamp is made and not printed, but the article speaks of the 'obrazaca predviđenih ovim pravilnikom', and čl. 98 st. 1 tač. f
counts form 12 among them, in the same chapter. The result does not rest on it alone: čl. 52 st. 2 itself has the stamp made 'prema obrascu broj 12', and a stamp
with a field the form does not have is not made by it. The reading of the form as a minimum is `no_clash_if_form_is_a_minimum`.
-/

namespace BihLaw.Findings.Bih2305

open BihLaw

/-- A stamp that a body bound by the rulebook has made. -/
structure Stamp where
  /-- the receipt stamp ('prijamni štambilj', čl. 51, 52), not one of the other stamps of čl. 101 -/
  receipt : Bool
  deriving DecidableEq, Repr

/-- The fields named by čl. 51 st. 5 or form 12. Where the two name one field differently ('Urudžbeni broj' and 'Redni broj', 'Prilozi' and 'Broj priloga') it is one
field here, so that the conflict does not come from a name. -/
inductive Field where
  | received
  | unit
  | classification
  | number
  | attachments
  /-- 'Vrijednosti' -/
  | values
  deriving DecidableEq, Repr

/-- The fields of form 12: 'PRIMLJENO: Ustrojbena jedinica | klasifikacijska oznaka | Redni broj | Broj priloga'. Its instructions 1 to 5 explain these five and no
other. 'Broj priloga' is no place for the amount: it takes the number of papers enclosed (instruction 5), and the fee is no enclosure (the second paragraph '(5)' of čl. 51). -/
def form12 : List Field := [.received, .unit, .classification, .number, .attachments]

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- čl. 51 st. 5 tač. g: 'U otisak prijemnog štambilja upisuje se u rubrike: … g) »Vrijednosti« – ukupan iznos upravne pristojbe, novca ili naznaku drugih
vrijednosti koje su priložene pismenu'; čl. 44 st. 1: 'a iznos novca upisati u odgovarajuću rubriku prijemnog štambilja'.
Condition: the stamp is the receipt stamp. What is asked of whoever has it made follows from the two: the amount can be entered in the field only if the stamp has it. -/
def valuesField : Norm Stamp (List Field) :=
  { source := src "čl. 51 st. 5 tač. g, čl. 44 st. 1"
    scope := fun s => s.receipt = true
    deontic := .duty fun _ fields => Field.values ∈ fields }

/-- čl. 52 st. 2: 'Prijamni štambilj izrađuje se prema obrascu broj 12.' With čl. 99 st. 1: 'Pri tiskanju obrazaca predviđenih ovim pravilnikom ne može se odstupiti
od oblika, veličine, sadržaja i kvalitete papira, koji su propisani ovim pravilnikom'; form 12 is a part of the rulebook (čl. 100).
Condition: the stamp is the receipt stamp. Asked: the fields of the form, none missing and none added. -/
def madeByForm : Norm Stamp (List Field) :=
  { source := src "čl. 52 st. 2, čl. 99 st. 1, Obrazac broj 12"
    scope := fun s => s.receipt = true
    deontic := .duty fun _ fields => ∀ f, f ∈ fields ↔ f ∈ form12 }

/-- Witness: a body has its receipt stamp made. With the field 'Vrijednosti' the stamp departs from form 12; without it the amount that comes with a document cannot be
entered where čl. 51 st. 5 tač. g and čl. 44 st. 1 want it. Both rules are about this one stamp, stand in one act and have no clause on priority. -/
theorem conflict : GenuineConflict valuesField madeByForm :=
  ⟨⟨true⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun _ h => absurd ((h.2 .values).1 h.1) (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- The form read as the least a stamp must have: a field may be added. -/
def formAsMinimum : Norm Stamp (List Field) :=
  { madeByForm with deontic := .duty fun _ fields => ∀ f, f ∈ form12 → f ∈ fields }

/-- The reading not taken: if an added field were no departure from the form, one stamp would keep both rules. Čl. 99 st. 1 forbids departing from the content, and an
added field changes it. -/
theorem no_clash_if_form_is_a_minimum (s : Stamp) : ¬ Collide valuesField formAsMinimum s :=
  fun h => h.2.2 (.values :: form12) ⟨.head _, fun _ hf => .tail _ hf⟩

/-- A document received and stamped. -/
structure Document where
  /-- money, a fee or another value is enclosed with it -/
  valueEnclosed : Bool
  deriving DecidableEq, Repr

/-- The imprint on the document: its fields, and the field in which the amount is entered (`none`: in no field, beside the others or beside the imprint). -/
structure Imprint where
  fields : List Field
  amountIn : Option Field
  deriving DecidableEq, Repr

/-- čl. 51 st. 5 tač. g and čl. 44 st. 1 read by document: only where a value is enclosed. -/
def entryByDocument : Norm Document Imprint :=
  { source := valuesField.source
    scope := fun d => d.valueEnclosed = true
    deontic := .duty fun _ i => Field.values ∈ i.fields ∧ i.amountIn = some .values }

/-- čl. 52 st. 2 read by document: every imprint is that of form 12. -/
def imprintByDocument : Norm Document Imprint :=
  { source := madeByForm.source
    scope := fun _ => True
    deontic := .duty fun _ i => ∀ f, f ∈ i.fields ↔ f ∈ form12 }

/-- The two collide on a document with money on this reading too. -/
theorem collide_by_document : Collide entryByDocument imprintByDocument ⟨true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    fun _ h => absurd ((h.2 .values).1 h.1.1) (by decide)⟩

/-- The reading not taken: document by document, the rule on values is strictly narrower and prevails as the special one. The body would then need a second receipt stamp
for documents with money, which the rulebook does not know, or a field on every stamp, which is the departure from the form again. -/
theorem settled_if_read_by_document : Settled entryByDocument imprintByDocument :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨false⟩, trivial, by show ¬ _ = _; decide⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The entry without a field: the amount is only written down somewhere. -/
def entryAnywhere : Norm Document Imprint :=
  { entryByDocument with deontic := .duty fun _ _ => True }

/-- The reading not taken: if the amount could stand in no field, the stamp of form 12 would do. So it is with the mark of the administrative procedure and the degree
of secrecy, which 'upisuju se i u otisak prijemnog štambilja' (čl. 26 st. 3), with no field named. For the amount the articles say 'u rubrike' and 'u odgovarajuću rubriku'. -/
theorem no_clash_if_no_field_is_needed (d : Document) : ¬ Collide entryAnywhere imprintByDocument d :=
  fun h => h.2.2 ⟨form12, none⟩ ⟨trivial, fun _ => Iff.rfl⟩

end BihLaw.Findings.Bih2305
