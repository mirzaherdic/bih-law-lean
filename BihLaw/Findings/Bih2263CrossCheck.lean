import BihLaw.Defeasible

/-!
# BIH-2263, blind cross-check (MH-1971)

Independent second formalization, from the claim and the corpus text only. Čl. 389 st. 1 (an official or responsible person who
enters untrue data in an official or business document or book) runs from six months to five years; čl. 261 st. 1 (whoever
enters untrue data in business books they must keep by law) allows a fine or prison up to three years. Čl. 49 st. 1 binds the
court to 'granicama koje su zakonom propisane za to krivično djelo'. The witness sentence lies above the lower ceiling, so
mitigation (čl. 50, 51) does not touch it.
-/

namespace BihLaw.Findings.Bih2263CrossCheck

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- The sentence for the offence: a fine ('novčana kazna', čl. 47) or prison in full months ('kazna zatvora', čl. 43). -/
inductive Sentence where
  | fine
  | prison (months : Nat)

/-- Prison from `lo` to `hi` months, no fine. Where an article names no minimum, `lo` is the one month (30 days) of čl. 43 st. 1. -/
def PrisonBand (lo hi : Nat) : Sentence → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'novčanom kaznom ili kaznom zatvora do' `hi` months. -/
def FineOrPrison (hi : Nat) : Sentence → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

/-- One person's dealing with one book, document or file. Both offences need intent (čl. 37); negligence is punished by neither. -/
structure Situation where
  /-- 'službena osoba' (čl. 2 st. 3) in the Federation -/
  official : Bool
  /-- 'odgovorna osoba' (čl. 2 st. 6) in the Federation: a person in a company or other legal person entrusted with such duties -/
  responsible : Bool
  /-- 'službena isprava, knjiga ili spis' -/
  officialRecord : Bool
  /-- 'poslovna' (čl. 389), 'poslovna ili trgovačka' (čl. 261) 'knjiga, isprava ili spis' -/
  businessRecord : Bool
  /-- the offender 'je dužan voditi' it 'na osnovu zakona ili drugog propisa' -/
  mustKeepByLaw : Bool
  /-- 'unese neistinite podatke' -/
  entersUntrueData : Bool
  /-- 'ne unese neki važan podatak' -/
  omitsImportantData : Bool
  /-- its content is untrue -/
  falseContent : Bool
  /-- 'svojim potpisom ili pečatom ovjeri' or 'omogući izradu', by signature or official seal -/
  bySignatureOrOfficialSeal : Bool
  /-- the same by another seal (only čl. 261: 'pečatom', where čl. 389 has 'službenim pečatom') -/
  byOtherSeal : Bool
  intent : Bool
  /-- done to avoid paying debts by causing a bankruptcy (čl. 244) -/
  falseBankruptcy : Bool

/-- Čl. 389 st. 1: 'Službena ili odgovorna osoba u Federaciji koja u službenu ili poslovnu ispravu, knjigu ili spis unese neistinite
podatke ili ne unese kakav važan podatak, ili svojim potpisom ili službenim pečatom ovjeri … s neistinitim sadržajem, ili koja svojim
potpisom ili službenim pečatom omogući izradu …, kaznit će se kaznom zatvora od šest mjeseci do pet godina'. -/
def officialForgery : Norm Situation Sentence where
  source := kz "čl. 389 st. 1, čl. 49 st. 1"
  scope s := (s.official = true ∨ s.responsible = true) ∧ (s.officialRecord = true ∨ s.businessRecord = true) ∧
    (s.entersUntrueData = true ∨ s.omitsImportantData = true ∨ (s.bySignatureOrOfficialSeal = true ∧ s.falseContent = true)) ∧
    s.intent = true
  deontic := .permission fun _ c => PrisonBand 6 60 c

/-- Čl. 261 st. 1: 'Ko u poslovne ili trgovačke knjige, isprave ili spise koje je dužan voditi na osnovu zakona ili drugog propisa unese
neistinite podatke ili ne unese neki važan podatak, ili svojim potpisom ili pečatom ovjeri … s neistinitim sadržajem, ili svojim
potpisom ili pečatom omogući izradu …, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine'. The words 'koje je dužan
voditi' stand in the first limb only. A false bankruptcy (čl. 244 st. 1 c) takes such bookkeeping into an offence of its own. -/
def falseBooks : Norm Situation Sentence where
  source := kz "čl. 261 st. 1, čl. 49 st. 1"
  scope s := s.businessRecord = true ∧
    ((s.mustKeepByLaw = true ∧ (s.entersUntrueData = true ∨ s.omitsImportantData = true)) ∨
      ((s.bySignatureOrOfficialSeal = true ∨ s.byOtherSeal = true) ∧ s.falseContent = true)) ∧
    s.intent = true
  exceptions := [{ source := kz "čl. 244 st. 1 tač. c", holds := fun s => s.falseBankruptcy = true }]
  deontic := .duty fun _ c => FineOrPrison 36 c

/-- The head of accounting of a company, who by law must keep its business books, knowingly enters sales that never took place. -/
def witness : Situation :=
  { official := false, responsible := true, officialRecord := false, businessRecord := true, mustKeepByLaw := true
    entersUntrueData := true, omitsImportantData := false, falseContent := true, bySignatureOrOfficialSeal := false
    byOtherSeal := false, intent := true, falseBankruptcy := false }

/-- Only čl. 389: the same in a business book no regulation requires. -/
def voluntaryBook : Situation := { witness with mustKeepByLaw := false }

/-- Only čl. 261: a sole trader, who is no person 'u privrednom društvu ili u drugoj pravnoj osobi', falsifies the books they must keep. -/
def soleTrader : Situation := { witness with responsible := false }

/-- The conditions cross, also when only untrue entries in business books are compared: both cases below are such entries. -/
theorem unsettled : ¬ Settled officialForgery falseBooks ∧ ¬ Settled falseBooks officialForgery :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := voluntaryBook)
      (by simp [officialForgery, voluntaryBook, witness]) (by simp [falseBooks, voluntaryBook, witness]))
    (not_moreSpecific_of (t := soleTrader)
      (by simp [falseBooks, soleTrader, witness]) (by simp [officialForgery, soleTrader, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The head of accounting of `witness` is a responsible person who enters untrue data in a business book (čl. 389), and the law makes them
keep that book (čl. 261). Čl. 389 st. 1 allows four years of prison; čl. 261 st. 1 stops at three. -/
theorem conflict : GenuineConflict officialForgery falseBooks := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 48, ?_, ?_⟩, unsettled⟩
  · simp [officialForgery, witness]
  · simp [officialForgery]
  · simp [falseBooks, witness]
  · simp [falseBooks, witness]
  · simp [PrisonBand]
  · simp [FineOrPrison]

/-- The bands part at the bottom too: a fine is within čl. 261 st. 1 and not within čl. 389 st. 1. -/
theorem fine_only_under_261 : FineOrPrison 36 .fine ∧ ¬ PrisonBand 6 60 .fine := by simp [FineOrPrison, PrisonBand]

/-- Čl. 261 st. 1 cut down to responsible persons who write in books they must keep. -/
def responsiblePersonsOnly : Norm Situation Sentence :=
  { falseBooks with scope := fun s => s.businessRecord = true ∧ s.mustKeepByLaw = true ∧
      (s.entersUntrueData = true ∨ s.omitsImportantData = true) ∧ s.intent = true ∧ s.responsible = true }

/-- Control: only if čl. 261 is cut down to responsible persons is it the narrower rule, and then it prevails. The article says 'Ko', so the
finding compares it whole. -/
theorem settled_if_only_responsible_persons : Settled responsiblePersonsOnly officialForgery :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨Or.inr h.2.2.2.2, Or.inr h.1, h.2.2.1.elim Or.inl (fun o => Or.inr (Or.inl o)), h.2.2.2.1⟩,
     voluntaryBook, by simp [officialForgery, voluntaryBook, witness], by simp [responsiblePersonsOnly, voluntaryBook]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one entry two offences (čl. 54 st. 1), each would have its own sentence and both bands could be honoured. -/
theorem no_collision_if_two : ∃ a b : Sentence, PrisonBand 6 60 a ∧ FineOrPrison 36 b :=
  ⟨.prison 48, .fine, by simp [PrisonBand], by simp [FineOrPrison]⟩

end BihLaw.Findings.Bih2263CrossCheck
