import BihLaw.Findings.Bih3940

/-!
# BIH-3941: entering and searching another person's home for an escaped prisoner who serves a misdemeanour sentence (RS law on the execution of sanctions čl. 183 st. 2) vs without a court decision only to catch the perpetrator of a criminal offence or to save people and property (Ustav Republike Srpske čl. 24)

Formalized in MH-2635.

**The law**:
* čl. 183 st. 2: 'U cilju neposrednog hvatanja odbjeglog lica, pripadnik službe obezbjeđenja i bez naredbe nadležnog suda o pretresanju, može ući u tuđi stan i ostale prostorije i po potrebi izvršiti pretres u mjeri u kojoj je potrebno da se pronađe i
  liši slobode odbjegli zatvorenik.'
* čl. 11 st. 1 tač. 3: 'zatvorenik je lice koje u kazneno-popravnoj ustanovi izdržava kaznu zatvora po pravosnažnoj sudskoj odluci izrečenoj u krivičnom ili prekršajnom postupku'. So čl. 183 covers misdemeanour prisoners by definition. Čl. 199 st. 1 applies the
  law to their sentence 'ako posebnim zakonom nije drugačije određeno'; the misdemeanour law (čl. 238) refers back to this law and has no rule of its own on escape.
* čl. 184 st. 3: leaving a work site outside the prison without leave is an escape ('Bjekstvom se smatra i svako samovoljno udaljenje iz … radilišta van Ustanove').

**The Constitution**, čl. 24: st. 1 'Stan je nepovrediv.' St. 2 'Zakonom se može propisati da službeno lice na osnovu naloga suda može ući u stan ili druge prostorije protiv volje njihovog držaoca i izvršiti pretres.' St. 3 'Službeno lice može, pod uslovima
utvrđenim zakonom, ući u tuđi stan ili druge prostorije i bez odluke suda izvršiti pretres ako je to neophodno radi hvatanja učinioca krivičnog djela ili radi spasavanja ljudi i imovine.'

**No criminal offence**: RS Krivični zakonik čl. 344 punishes only an escape 'upotrebom sile protiv nekog lica ili prijetnjom da će neposredno napasti na život ili tijelo'.

**Readings** (`Reading`):
* `.offender`, the theorem's: 'učinilac krivičnog djela' is someone who committed a criminal offence, by the earlier act, another one, or a forced escape.
* `.anyFugitive`: the words cover everyone who flees a sentence. Then nothing collides (`no_collision_if_any_fugitive`). Not taken: the law of the entity keeps criminal offences and misdemeanours apart, also in čl. 11 tač. 1 and 2 of this law.
* `.listForSearch`: st. 3 limits searches only and leaves a mere entry to the law. The search still collides (`conflict_if_list_for_search`).
The two witnesses of čl. 24 st. 2 are no part of the claim.
-/

namespace BihLaw.Findings.Bih3941

open Bih3756 (ustavSource unsettled prevails)
open Bih3940 (sanctionsSource)

inductive Sentence where
  | criminal
  | misdemeanour
  deriving Repr, DecidableEq

structure Pursuit where
  /-- the person sought escaped while serving a prison sentence (čl. 11 st. 1 tač. 3, 183 st. 2, 184 st. 3) -/
  escapedPrisoner : Bool
  /-- the proceedings in which that sentence was imposed -/
  sentence : Sentence
  /-- the entry serves the immediate capture of that person (čl. 183 st. 2) -/
  immediateCapture : Bool
  /-- a search is needed to find the person (čl. 183 st. 2) -/
  searchNeeded : Bool
  /-- the person sought has committed some other criminal offence, an escape by force or threat included (RS Krivični zakonik čl. 344) -/
  otherOffence : Bool
  /-- the holder of the home refuses entry -/
  againstWill : Bool
  /-- a court has ordered the entry or search of this home -/
  courtOrder : Bool
  /-- entry is necessary to save people or property -/
  saving : Bool
  deriving Repr

inductive Conduct where
  | stayOut
  | enter
  | enterAndSearch
  deriving Repr, DecidableEq

inductive Reading where
  | offender
  | anyFugitive
  | listForSearch
  deriving Repr, DecidableEq

/-- The person sought is the perpetrator of a criminal offence. -/
def Pursuit.offender (s : Pursuit) : Prop := s.sentence = .criminal ∨ s.otherOffence = true

/-- What the Constitution lets the guard do against the holder's will, on each reading. -/
def Reading.lawful : Reading → Pursuit → Conduct → Prop
  | .offender, s, c => c = .stayOut ∨ s.courtOrder = true ∨ s.saving = true ∨ s.offender
  | .anyFugitive, s, c => c = .stayOut ∨ s.courtOrder = true ∨ s.saving = true ∨ s.offender ∨ s.escapedPrisoner = true
  | .listForSearch, s, c => c ≠ .enterAndSearch ∨ s.courtOrder = true ∨ s.saving = true ∨ s.offender

/-- Čl. 183 st. 2 with čl. 11 st. 1 tač. 3 (quoted above): an escaped prisoner, whatever the sentence, and immediate capture. Allowed: to enter and, where needed, to search. -/
def mayEnter : Norm Pursuit Conduct :=
  { source := sanctionsSource "čl. 183 st. 2"
    scope := fun s => s.escapedPrisoner = true ∧ s.immediateCapture = true
    deontic := .permission fun s c => c = .enter ∨ (c = .enterAndSearch ∧ s.searchNeeded = true) }

/-- Constitution čl. 24 st. 1 to 3 (quoted above): a home, against the will of its holder. -/
def inviolable (r : Reading) : Norm Pursuit Conduct :=
  { source := ustavSource "čl. 24"
    scope := fun s => s.againstWill = true
    deontic := .duty fun s c => r.lawful s c }

/-- A misdemeanour prisoner, escaped without force, no other offence; a search is needed; the holder refuses; no court order and no danger. -/
def witness : Pursuit := ⟨true, .misdemeanour, true, true, false, true, false, false⟩

theorem law_applies : mayEnter.applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem const_applies (r : Reading) : (inviolable r).applies witness := Norm.applies_of_no_exceptions rfl rfl

theorem not_offender : ¬ witness.offender := fun h => h.elim (fun h => Sentence.noConfusion h) (fun h => Bool.noConfusion h)

/-- The witness in words: a person serving thirty days for a misdemeanour walks away from a work site outside the prison, without force, and goes into the flat of an acquaintance who knows nothing of the escape. The guard follows at once; the
acquaintance refuses entry. Nobody is in danger and no court has been asked. Čl. 183 st. 2 lets the guard enter and search. The Constitution keeps the home closed: the person sought has committed no criminal offence and nobody is being saved. -/
theorem conflict : GenuineConflict mayEnter (inviolable .offender) :=
  ⟨witness, ⟨law_applies, const_applies _, .enterAndSearch, .inr ⟨rfl, rfl⟩,
    fun h => h.elim (fun h => Conduct.noConfusion h) fun h => h.elim (fun h => Bool.noConfusion h) fun h => h.elim (fun h => Bool.noConfusion h) not_offender⟩,
    unsettled rfl rfl id id⟩

theorem constitution_prevails : Prevails (inviolable .offender) mayEnter witness :=
  prevails rfl rfl rfl id id (const_applies _) law_applies

/-- If st. 3 limits searches only, the search still collides. -/
theorem conflict_if_list_for_search : GenuineConflict mayEnter (inviolable .listForSearch) :=
  ⟨witness, ⟨law_applies, const_applies _, .enterAndSearch, .inr ⟨rfl, rfl⟩,
    fun h => h.elim (fun h => h rfl) fun h => h.elim (fun h => Bool.noConfusion h) fun h => h.elim (fun h => Bool.noConfusion h) not_offender⟩,
    unsettled rfl rfl id id⟩

/-! ## Controls -/

/-- For a prisoner convicted of a criminal offence nothing collides. -/
theorem no_collision_if_criminal_sentence (s : Pursuit) (h : s.sentence = .criminal) : ¬ Collide mayEnter (inviolable .offender) s := by
  rintro ⟨_, _, _, _, hn⟩
  exact hn (.inr (.inr (.inr (.inl h))))

/-- Nor for one who escaped by force or threat or committed another offence. -/
theorem no_collision_if_other_offence (s : Pursuit) (h : s.otherOffence = true) : ¬ Collide mayEnter (inviolable .offender) s := by
  rintro ⟨_, _, _, _, hn⟩
  exact hn (.inr (.inr (.inr (.inr h))))

/-- If 'učinilac krivičnog djela' covers every escaped prisoner, nothing collides. -/
theorem no_collision_if_any_fugitive (s : Pursuit) : ¬ Collide mayEnter (inviolable .anyFugitive) s := by
  rintro ⟨hl, _, _, _, hn⟩
  exact hn (.inr (.inr (.inr (.inr hl.1.1))))

end BihLaw.Findings.Bih3941
