import BihLaw.Defeasible

/-!
# BIH-3488, blind cross-check (MH-2552)

Independent second formalization, from the claim and the corpus text only. Čl. 262 st. 2 (untrue data in business books kept under a law) and čl. 349 st. 1
(untrue data entered by an official or responsible person) punish the same entry, with different lowest sentences. Čl. 52 st. 1 binds the court to
'granicama koje su zakonom propisane za to krivično djelo'; čl. 46 st. 1 gives the lowest sentence where an article names none.
-/

namespace BihLaw.Findings.Bih3488CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- The sentence for one offence: 'kazna zatvora' in full months, and whether a 'novčana kazna' is imposed beside it. A fine
as the only punishment is lawful under neither article. -/
structure Sentence where
  months : Nat
  fine : Bool
  deriving DecidableEq

/-- Prison between two limits. A band that lays down no fine leaves `fine` open, because čl. 44 st. 5 allows one for offences 'iz
koristoljublja'. A missing lower limit is three months (čl. 46 st. 1). -/
def Prison (lo hi : Nat) (p : Sentence) : Prop := lo ≤ p.months ∧ p.months ≤ hi

/-- '… i novčanom kaznom': both punishments. -/
def PrisonAndFine (lo hi : Nat) (p : Sentence) : Prop := Prison lo hi p ∧ p.fine = true

/-- Who acts. -/
inductive Person where
  /-- 'službeno lice' (čl. 123 st. 1 tač. 3) -/
  | official
  /-- 'odgovorno lice u pravnom licu' (čl. 123 st. 1 tač. 6): manages, supervises or does other work of the legal person's activity -/
  | responsibleInLegalPerson
  /-- 'preduzetnik', a natural person; the code names it beside the responsible person (čl. 250 st. 1, 265 st. 1) -/
  | soleTrader
  | other
  deriving DecidableEq

/-- What is done with the book, document or file. -/
inductive Act where
  /-- 'unese neistinite podatke' -/
  | entersUntrue
  /-- 'ne unese neki važan podatak' -/
  | leavesOutImportant
  /-- certifies an untrue one by signature or stamp -/
  | certifiesUntrue
  /-- makes it possible, by signature or stamp, that an untrue one is made -/
  | enablesUntrue
  /-- 'upotrijebi kao pravu' -/
  | usesUntrue
  deriving DecidableEq

/-- One act on one book, document or file. Cases in which the punishment may be mitigated (čl. 53) are left out. -/
structure Situation where
  person : Person
  act : Act
  /-- 'poslovna ili trgovačka' book, document or file -/
  business : Bool
  /-- 'službena' book, document or file -/
  officialDocument : Bool
  /-- 'koje je dužan da vodi na osnovu zakona ili drugog propisa': the person has to keep it, for themselves or for the legal person whose
  books are entrusted to them -/
  keptUnderLaw : Bool

/-- Čl. 349 st. 1: 'Službeno ili odgovorno lice koje u službenu ili poslovnu ispravu, knjigu ili spis unese neistinite podatke ili ne
unese neki važan podatak, ili svojim potpisom … ovjeri … ili koje … omogući pravljenje takve isprave …, kazniće se kaznom zatvora do pet
godina.' Using it is in st. 2. The least prison sentence is three months (čl. 46 st. 1). -/
def falseRecord : Norm Situation Sentence where
  source := kz "čl. 349 st. 1, čl. 46 st. 1, čl. 52 st. 1"
  scope s := (s.person = .official ∨ s.person = .responsibleInLegalPerson) ∧
    (s.business = true ∨ s.officialDocument = true) ∧ s.act ≠ .usesUntrue
  deontic := .permission fun _ => Prison 3 60

/-- Čl. 262 st. 2: 'Kaznom iz stava 1. ovog člana [šest mjeseci do pet godina] kazniće se i ko u poslovne ili trgovačke knjige, isprave ili
spise koje je dužan da vodi na osnovu zakona ili drugog propisa, unese neistinite podatke ili ne unese neki važan podatak, ili … ovjeri …, ili …
omogući pravljenje … ili ko takvu … knjigu, ispravu ili spis upotrijebi kao pravu.' Anyone who has the duty: 'ko'. -/
def falseBooks : Norm Situation Sentence where
  source := kz "čl. 262 st. 1, 2, čl. 52 st. 1"
  scope s := s.business = true ∧ s.keptUnderLaw = true
  deontic := .duty fun _ => Prison 6 60

/-- The head of accounting of a company enters an invoice that was never issued in the general ledger. The company is a taxpayer under the RS
Zakon o porezu na dobit, whose čl. 56 st. 1 obliges it to 'vođenje poslovnih knjiga'. -/
def witness : Situation :=
  { person := .responsibleInLegalPerson, act := .entersUntrue, business := true, officialDocument := false, keptUnderLaw := true }

/-- Only čl. 262: a sole trader falsifies their own books, which the RS Zakon o porezu na dohodak čl. 27 st. 1 obliges them to keep. -/
def soleTrader : Situation := { witness with person := .soleTrader }

/-- Only čl. 349: a business document that no law obliges anyone to keep. -/
def voluntaryRecord : Situation := { witness with keptUnderLaw := false }

/-- The conditions cross, already for the one act 'unese neistinite podatke', and no clause on priority orders the two articles. -/
theorem unsettled : ¬ Settled falseRecord falseBooks ∧ ¬ Settled falseBooks falseRecord :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := voluntaryRecord)
      (by simp [falseRecord, voluntaryRecord, witness]) (by simp [falseBooks, voluntaryRecord]))
    (not_moreSpecific_of (t := soleTrader)
      (by simp [falseBooks, soleTrader, witness]) (by simp [falseRecord, soleTrader]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The accountant of `witness` is a responsible person who enters untrue data in a business book (čl. 349 st. 1), and the book is one that a law
obliges to keep (čl. 262 st. 2). Four months of prison is within the first band and below the six months of the second. -/
theorem conflict : GenuineConflict falseRecord falseBooks := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨4, false⟩, ?_, ?_⟩, unsettled⟩
  · simp [falseRecord, witness]
  · simp [falseRecord]
  · simp [falseBooks, witness]
  · simp [falseBooks]
  · simp [Prison]
  · simp [Prison]

/-- Čl. 262 st. 2 without sole traders, others, and the use of the untrue book. -/
def booksOfLegalPersonsOnly : Norm Situation Sentence :=
  { falseBooks with scope := fun s => falseBooks.scope s ∧ (s.person = .official ∨ s.person = .responsibleInLegalPerson) ∧
      s.act ≠ .usesUntrue }

/-- Control: if čl. 262 st. 2 bound only responsible persons of legal persons, for the acts čl. 349 st. 1 names, it would be the special rule
and prevail. Its 'ko' has no such limit, and sole traders must keep books too. -/
theorem settled_if_legal_persons_only : Settled booksOfLegalPersonsOnly falseRecord :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by
      intro t ⟨⟨hb, _⟩, hp, ha⟩
      exact ⟨hp, .inl hb, ha⟩,
     voluntaryRecord, by simp [falseRecord, voluntaryRecord, witness],
     by simp [booksOfLegalPersonsOnly, falseBooks, voluntaryRecord]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one entry two offences ('više krivičnih djela', čl. 56 st. 1), each would have its own sentence. -/
theorem no_collision_if_two : ∃ a b : Sentence, Prison 3 60 a ∧ Prison 6 60 b :=
  ⟨⟨4, false⟩, ⟨12, false⟩, by simp [Prison], by simp [Prison]⟩

end BihLaw.Findings.Bih3488CrossCheck
