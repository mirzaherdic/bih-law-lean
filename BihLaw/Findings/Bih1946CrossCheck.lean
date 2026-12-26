import BihLaw.Defeasible

/-!
# BIH-1946, cross-check (MH-1748)

Second formalization, written without reading `BihLaw.Findings.Bih1946` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1748 and the text in `corpus/`.

**The instruction** (Uputstvo o načinu vođenja matičnih knjiga). Tač. 96 st. 1: "U matičnu knjigu državljana (Obrazac
broj 2) upisuju se i lica iz člana 40. stav 1. Zakona o državljanstvu Federacije BiH, a to znači lica rođena i upisana u
matičnu knjigu rođenih na teritoriji Republike Srpske koja su na dan 6. 4. 1992. godine, kao i u momentu podnošenja zahtjeva
za sticanje državljanstva Federacije, imala prebivalište na teritoriji Federacije." St. 2: on the final decision of the
cantonal ministry. The citizenship law it cites was replaced by 34/16; čl. 32 st. 1 b and 47 st. 1 of the new one describe
the same persons in the same words, and tač. 96 defines them itself.

**The law** (Zakon o matičnim knjigama). Čl. 22 st. 2 tač. 3: "lica koja su rođena i upisana u matične knjige rođenih na
teritoriji Republike Srpske a stiču državljanstvo Federacije u skladu sa Zakonom o državljanstvu Federacije". Čl. 22 st. 1
tač. 2: for them "upisuju se podaci: prezime, ime (djevojačko prezime), prezime i ime oca, …, prezime nakon sklapanjanja
braka". St. 1 tač. 1 has another list, for the persons of st. 2 tač. 1 and 2.

**What each form holds.** The printed forms are not in the corpus. The instruction says it in words: the data of čl. 22
st. 1 tač. 1 "upisuju se … na Obrascu broj 2 i Obrascu broj 2A" (tač. 94), those of tač. 2 "na Obrascu broj 2B" (tač. 95
st. 1); data go into the form's columns (tač. 3), and those of čl. 22 must be entered ("obavezno se upisuju", tač. 16 st. 3).

**One entry.** The basic entry is the first entry of the fact, with its own number, in the columns of the register (tač. 15 a),
so conduct is the form on which it is made. `conflict_with_several_forms` treats entries on several forms at once.

**Other rules looked at.** Čl. 45 st. 3 of the rulebook of 85/16 sends the persons of čl. 27 st. 1 and 47 st. 1 of the
citizenship law to Obrazac 2 "odnosno" Obrazac 2B, as the cantonal decision says, "na način utvrđen u … tačke 93. do 98.
Uputstva": it does not repeal tač. 96 but refers to it.
-/

namespace BihLaw.Findings.Bih1946CrossCheck

open BihLaw

/-- A person whose acquisition of the Federation's citizenship is to be entered in the special register of citizens. -/
structure Situation where
  /-- born on the territory of Republika Srpska -/
  bornInRS : Bool
  /-- entered in a register of births there -/
  inRSBirthRegister : Bool
  /-- citizen of Bosnia and Herzegovina -/
  bihCitizen : Bool
  /-- citizen of Republika Srpska (čl. 22 st. 2 tač. 1) -/
  rsCitizen : Bool
  /-- residence in the Federation on 6. 4. 1992 -/
  residentOn6April1992 : Bool
  /-- residence in the Federation when applying for its citizenship -/
  residentOnApplication : Bool
  /-- acquires the Federation's citizenship under its citizenship law, by a final decision -/
  acquiresByFinalDecision : Bool
  deriving DecidableEq, Repr

inductive Form where
  | obrazac2 | obrazac2A | obrazac2B
  deriving DecidableEq, Repr

/-- The data named in čl. 22 st. 1. -/
inductive Datum where
  | prezime | ime | imeJednogRoditelja | djevojackoPrezime | otac | majka | spol | datumRodjenja | mjestoRodjenja
  | drzavljanstvoBiHIEntiteta | promjenaIPrestanak | jmb | prebivaliste | drzavljanstvoRanijeDrzave
  | brojIDatumRjesenja | bracnoStanje | bracniDrug | datumBraka | mjestoBraka | prezimeNakonBraka
  deriving DecidableEq, Repr

/-- Čl. 22 st. 1 tač. 1. -/
def dataItem1 : List Datum :=
  [.prezime, .imeJednogRoditelja, .ime, .spol, .datumRodjenja, .mjestoRodjenja, .drzavljanstvoBiHIEntiteta,
   .promjenaIPrestanak, .jmb, .prebivaliste, .brojIDatumRjesenja]

/-- Čl. 22 st. 1 tač. 2. -/
def dataItem2 : List Datum :=
  [.prezime, .ime, .djevojackoPrezime, .otac, .majka, .spol, .datumRodjenja, .mjestoRodjenja,
   .drzavljanstvoRanijeDrzave, .brojIDatumRjesenja, .bracnoStanje, .bracniDrug, .datumBraka, .mjestoBraka,
   .prezimeNakonBraka]

/-- Tač. 94 and 95 st. 1 of the instruction: which data are entered on which form. -/
def Form.holds : Form → List Datum
  | .obrazac2 => dataItem1
  | .obrazac2A => dataItem1
  | .obrazac2B => dataItem2

/-- Čl. 22 st. 2 tač. 1: "državljani Bosne i Hercegovine i Republike Srpske koji na osnovu prebivališta u Federaciji …
stiču pravo na državljanstvo Federacije, odnosno pravo na promjenu entitetskog državljanstva". -/
def ItemOne (s : Situation) : Prop :=
  s.bihCitizen = true ∧ s.rsCitizen = true ∧ s.residentOnApplication = true ∧ s.acquiresByFinalDecision = true

/-- Tač. 96: persons born and entered in RS, resident in the Federation on 6. 4. 1992 and when applying, whose acquisition is
decided finally, are entered on Obrazac 2. BiH citizenship comes from the article of the citizenship law it cites. -/
def instruction : Duty Situation Form where
  source :=
    { jurisdiction := .fbih, rank := .bylaw
      act := "Uputstvo o načinu vođenja matičnih knjiga"
      gazette := "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15"
      article := "čl. 96 st. 1" }
  applies s := s.bornInRS = true ∧ s.inRSBirthRegister = true ∧ s.bihCitizen = true ∧
    s.residentOn6April1992 = true ∧ s.residentOnApplication = true ∧ s.acquiresByFinalDecision = true
  compliant _ f := f = .obrazac2

/-- Čl. 22 st. 1 tač. 2 with st. 2 tač. 3: for a person born and entered in RS who acquires the Federation's citizenship, all
the data of tač. 2 are entered. Who is also a person of st. 2 tač. 1 falls under both lists, and the law does not say which
counts; the model lets either do, so nothing rests on that overlap. -/
def law : Duty Situation Form where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o matičnim knjigama"
      gazette := "Službene novine Federacije BiH 37/12, 80/14"
      article := "čl. 22 st. 1 tač. 2" }
  applies s := s.bornInRS = true ∧ s.inRSBirthRegister = true ∧ s.acquiresByFinalDecision = true
  compliant s f := (∀ d ∈ dataItem2, d ∈ f.holds) ∨ (ItemOne s ∧ ∀ d ∈ dataItem1, d ∈ f.holds)

def witness : Situation :=
  { bornInRS := true, inRSBirthRegister := true, bihCitizen := true, rsCitizen := false
    residentOn6April1992 := true, residentOnApplication := true, acquiresByFinalDecision := true }

/-- A citizen of BiH born in Banja Luka and entered in its register of births lived in Zenica on 6. 4. 1992 and still does,
is not a citizen of RS, and gets the Federation's citizenship by a final decision of the cantonal ministry. Tač. 96 puts the
entry on Obrazac 2, which has no place for the parents' full names, the earlier state's citizenship or the marriage; čl. 22
requires them for this person. A bylaw against its law: no reconciling rule applies. -/
theorem conflict : GenuineConflict instruction.toNorm law.toNorm := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [Duty.toNorm, instruction, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [Duty.toNorm, law, witness])
  · intro f ⟨hf, hl⟩
    have hf' : f = .obrazac2 := hf
    subst hf'
    rcases hl with h | h
    · exact absurd (h .otac (by decide)) (by decide)
    · exact absurd h.1.2.1 (by decide)

/-- *Lex superior*: in the witness the law is the norm to apply. -/
theorem law_prevails : Prevails law.toNorm instruction.toNorm witness :=
  (superior_beats_posterior (a := law.toNorm) (b := instruction.toNorm) (s := witness) rfl (by decide)
    (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl (by simp [Duty.toNorm, law, witness]))
    (Norm.applies_of_no_exceptions rfl (by simp [Duty.toNorm, instruction, witness]))).2

/-- The law can be met: Obrazac 2B holds all it asks for. -/
theorem law_met_on_2B (s : Situation) : law.compliant s .obrazac2B := Or.inl (fun _ h => h)

/-- Control: a person who is also a citizen of RS changing entity citizenship is a person of čl. 22 st. 2 tač. 1 too, and in
this model nothing collides. -/
theorem no_collision_if_item_one (s : Situation) (h : ItemOne s) :
    ¬ Collide instruction.toNorm law.toNorm s :=
  fun hc => hc.2.2 .obrazac2 ⟨rfl, Or.inr ⟨h, fun _ hd => hd⟩⟩

/-! ## Entries on several forms at once -/

/-- Tač. 96 where the registrar may use several forms: Obrazac 2 is among them. -/
def instructionSeveral : Duty Situation (List Form) :=
  { source := instruction.source, applies := instruction.applies, compliant := fun _ fs => .obrazac2 ∈ fs }

/-- Čl. 22 st. 1 read as a closed list ("upisuju se podaci … i to"; tač. 16 st. 3 of the instruction: "mogu upisati samo oni
podaci … koji su zakonom … predviđeni"): all the data of the person's item and no others. -/
def lawClosedList : Duty Situation (List Form) :=
  { source := law.source, applies := law.applies
    compliant := fun s fs =>
      (∀ d, d ∈ dataItem2 ↔ ∃ f ∈ fs, d ∈ f.holds) ∨ (ItemOne s ∧ ∀ d, d ∈ dataItem1 ↔ ∃ f ∈ fs, d ∈ f.holds) }

/-- With the closed list a second entry on Obrazac 2B does not help: Obrazac 2 still records the JMB and residence. -/
theorem conflict_with_several_forms : GenuineConflict instructionSeveral.toNorm lawClosedList.toNorm := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [Duty.toNorm, instructionSeveral, instruction, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [Duty.toNorm, lawClosedList, law, witness])
  · intro fs ⟨hf, hl⟩
    have hf' : Form.obrazac2 ∈ fs := hf
    rcases hl with h | h
    · exact absurd ((h .jmb).2 ⟨.obrazac2, hf', by decide⟩) (by decide)
    · exact absurd h.1.2.1 (by decide)

/-- Control: if a double entry were lawful and the list only a minimum, entries on Obrazac 2 and 2B together would give both
what they ask. The finding rests on one entry per person or on the closed list. -/
theorem double_entry_meets_minimum :
    instructionSeveral.compliant witness [.obrazac2, .obrazac2B] ∧
      ∀ d ∈ dataItem2, ∃ f ∈ [Form.obrazac2, Form.obrazac2B], d ∈ f.holds :=
  ⟨by simp [instructionSeveral], fun _ h => ⟨.obrazac2B, by simp, h⟩⟩

end BihLaw.Findings.Bih1946CrossCheck
