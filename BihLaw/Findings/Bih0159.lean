import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0159: basis for establishing incapacity: examination and finding by a doctor 'of the appropriate specialty' (ZZO čl. 76 st. 1) vs examination and finding by the chosen doctor, who may be a non-specialist doctor of medicine (Pravilnik o postupku utvrđivanja privremene spriječenosti za rad čl. 5 st. 1, čl. 2 st. 1)

Zakon o obaveznom zdravstvenom osiguranju (RS; Službeni glasnik Republike Srpske 93/22, 132/22, 67/26; not an
official consolidated text, the corpus's consolidation; čl. 76 st. 1 as worded by 132/22 čl. 12, which deleted
'duže od 30 dana'; čl. 74 as replaced by 67/26 čl. 33) and the Правилник о поступку утврђивања привремене
спријечености за рад (Službeni glasnik Republike Srpske 82/26), adopted by the Fund's Management Board under ZZO
čl. 76 st. 5. Formalized in MH-451.

The law. ZZO čl. 76 st. 1: 'Postojanje osnova i dužina privremene spriječenosti za rad utvrđuje se na osnovu
pregleda osiguranika izvršenog od strane doktora medicine odgovarajuće grane specijalnosti u zdravstvenoj ustanovi
iz člana 46. stav 1. ovog zakona i medicinskog nalaza doktora medicine odgovarajuće grane specijalnosti kojim se
izjasnio da osiguranik nije sposoban za rad, a za osigurano lice koje je nepokretno ili teško pokretno, trudnice,
kao i za osiguranike koji su oboljeli od zaraznih bolesti … utvrđivanje … može se izvršiti na osnovu medicinske
dokumentacije, bez prisustva osiguranika.' Since 132/22 it covers every establishment, also the first 30 days,
which čl. 74 st. 1 gives to the 'doktor medicine u timu porodične medicine kod kojeg je lice registrovano'.
čl. 74 st. 1 names who establishes (competence); čl. 76 st. 1 says on what basis. Both are honoured where the
team doctor establishes the incapacity on a specialist's examination and finding.

The rulebook. čl. 5 st. 1: 'Постојање основа и дужине привремене спријечености за рад утврђује се на основу
прегледа и медицинског налаза изабраног доктора медицине у тиму породичне медицине или доктора медицине
одговарајуће гране специјалности у здравственој установи са којом Фонд има закључен одговарајући уговор којим се
изјаснио да осигураник Фонда није способан за рад.' čl. 2 st. 1 defines the chosen doctor: 'доктор медицине
специјалиста породичне медицине или доктор медицине или доктор медицине специјалиста друге гране медицине … код
кога је осигураник Фонда регистрован … и коме је Фонд додијелио шифру за утврђивање привремене спријечености за
рад.' A family medicine team may lawfully be led by a doctor of medicine without specialisation (Zakon o
zdravstvenoj zaštiti čl. 58 st. 6; čl. 224 st. 1, until 31 December 2030).

Reading of 'doktor medicine odgovarajuće grane specijalnosti'. Whatever the 'appropriate' branch is (the one of the
diagnosis, or family medicine for the incapacity the team doctor establishes), a doctor of medicine without
specialisation is a specialist of no branch. The law norm below is written on the reading most favourable to the
rulebook: any specialist (of whatever branch) counts, the chosen doctor included where a specialist. On that
reading the collision is confined to chosen doctors without specialisation (`no_collision_with_specialist`); on
the stricter reading (the branch of the diagnosis) it is wider. BIH-0150 (rejected) read the ZZO's 'doktor medicine
specijalista porodične medicine' (čl. 31 st. 1, 74 st. 7, 76 st. 2–4) as the name of the registered team doctor;
'odgovarajuće grane specijalnosti' in čl. 76 st. 1 names no doctor: it is a requirement on the basis, and the law
is followable without it being read away (the non-specialist doctor refers to a specialist).

Modelling choices.
* Situation: an establishment of temporary incapacity of up to 30 days for the insured person's own illness
  (care of a family member, rulebook čl. 7, is left out of the situation type; applies to both norms): the
  qualification of the chosen doctor, whether that doctor works in a contracted institution and holds the Fund's
  code, whether the person is among those for whom documents suffice (immobile, pregnant, infectious, not in
  hospital), and whether the person is in hospital or in one of the other cases of ZZO čl. 74 st. 6 (no
  establishment is made: an exception to both norms, as rulebook čl. 4 st. 2 repeats).
* Conduct: the basis of the establishment: the chosen doctor's own examination and finding, a specialist's
  examination and finding in a contracted institution, or the medical documents alone.
* No priority clause: ZZO čl. 76 st. 5–6 lets the rulebook prescribe the procedure and the 'vrsta medicinske
  dokumentacije', not the basis of čl. 76 st. 1; neither text yields to the other.
-/

namespace BihLaw.Findings.Bih0159

/-- The qualification of the chosen doctor (rulebook čl. 2 st. 1). -/
inductive Qualification where
  | familyMedicineSpecialist
  /-- A doctor of medicine without specialisation (Zakon o zdravstvenoj zaštiti čl. 58 st. 6, čl. 224 st. 1). -/
  | doctorOfMedicine
  | otherSpecialist
  deriving Repr, DecidableEq

/-- An establishment of temporary incapacity of up to 30 days for the insured person's own illness. -/
structure Establishment where
  chosen : Qualification
  /-- The chosen doctor works in an institution under contract with the Fund (ZZO čl. 46 st. 1). -/
  contracted : Bool
  /-- The Fund gave the chosen doctor the code for establishing incapacity (rulebook čl. 2 st. 1). -/
  fundCode : Bool
  /-- The person is immobile or hardly mobile, pregnant, or ill with or isolated for an infectious disease, and
  not in hospital (ZZO čl. 76 st. 1, second half; rulebook čl. 4 st. 3). -/
  documentsSuffice : Bool
  /-- Hospital treatment, accompanying a hospitalised person, or approved continuous treatment of a child abroad
  (ZZO čl. 74 st. 6; rulebook čl. 4 st. 2). -/
  deemedCase : Bool
  deriving Repr

/-- The basis on which the incapacity is established. -/
inductive Basis where
  /-- The chosen doctor's own examination and medical finding. -/
  | chosenDoctorExam
  /-- The examination and finding of a specialist doctor of medicine in a contracted institution. -/
  | specialistExam
  /-- The medical documents, without the person present. -/
  | documentsOnly
  deriving Repr, DecidableEq

def zzoSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку утврђивања привремене спријечености за рад",
    gazette := "Službeni glasnik Republike Srpske 82/26", article }

/-- The chosen doctor is a specialist of some branch. -/
def Qualification.isSpecialist : Qualification → Bool
  | .doctorOfMedicine => false
  | _ => true

/-- ZZO čl. 74 st. 6: "Privremenom spriječenošću za rad za koju se ne vrši utvrđivanje u skladu sa st. 1. do 4.
ovog člana … smatra se odsustvo sa rada: 1) za vrijeme bolničkog liječenja, …". -/
def deemedLaw : Exception Establishment :=
  { source := zzoSource "čl. 74 st. 6", holds := fun e => e.deemedCase = true }

/-- Rulebook čl. 4 st. 2: "… сматра се да је осигураник Фонда привремено спријечен за рад за вријеме док се
налази на болничком лијечењу, … те се за то вријеме не врши оцјена привремене спријечености за рад." -/
def deemedRulebook : Exception Establishment :=
  { source := rulebookSource "čl. 4 st. 2", holds := fun e => e.deemedCase = true }

/-- ZZO čl. 76 st. 1: "Postojanje osnova i dužina privremene spriječenosti za rad utvrđuje se na osnovu pregleda
osiguranika izvršenog od strane doktora medicine odgovarajuće grane specijalnosti u zdravstvenoj ustanovi iz člana
46. stav 1. ovog zakona i medicinskog nalaza doktora medicine odgovarajuće grane specijalnosti kojim se izjasnio da
osiguranik nije sposoban za rad, a za osigurano lice koje je nepokretno ili teško pokretno, trudnice, kao i za
osiguranike koji su oboljeli od zaraznih bolesti … utvrđivanje privremene spriječenosti za rad može se izvršiti na
osnovu medicinske dokumentacije, bez prisustva osiguranika."

Conditions encoded: every establishment (since 132/22). Exception: the cases of čl. 74 st. 6. Compliant: a
specialist's examination and finding; the chosen doctor's own, where the chosen doctor is a specialist (of any
branch: the reading most favourable to the rulebook) in a contracted institution; documents alone, where they
suffice. -/
def lawBasis : Norm Establishment Basis :=
  { source := zzoSource "čl. 76 st. 1"
    scope := fun _ => True
    exceptions := [deemedLaw]
    deontic := .duty fun e b =>
      b = .specialistExam ∨
        (b = .chosenDoctorExam ∧ e.chosen.isSpecialist = true ∧ e.contracted = true) ∨
        (b = .documentsOnly ∧ e.documentsSuffice = true) }

/-- Rulebook čl. 5 st. 1: "Постојање основа и дужине привремене спријечености за рад утврђује се на основу
прегледа и медицинског налаза изабраног доктора медицине у тиму породичне медицине или доктора медицине
одговарајуће гране специјалности у здравственој установи са којом Фонд има закључен одговарајући уговор којим се
изјаснио да осигураник Фонда није способан за рад.", with čl. 2 st. 1 ("… изабрани доктор медицине у тиму
породичне медицине: доктор медицине специјалиста породичне медицине или доктор медицине или доктор медицине
специјалиста друге гране медицине …, код кога је осигураник Фонда регистрован … и коме је Фонд додијелио шифру за
утврђивање привремене спријечености за рад").

Conditions encoded: the chosen doctor (of any of the three qualifications) works in a contracted institution and
holds the Fund's code. Exception: rulebook čl. 4 st. 2. Allows: the chosen doctor's own examination and finding,
or a specialist's. -/
def rulebookBasis : Norm Establishment Basis :=
  { source := rulebookSource "čl. 5 st. 1, čl. 2 st. 1"
    scope := fun e => e.contracted = true ∧ e.fundCode = true
    exceptions := [deemedRulebook]
    deontic := .permission fun _ b => b = .chosenDoctorExam ∨ b = .specialistExam }

/-- Witness: a worker registered with a family medicine team led by a doctor of medicine without specialisation,
in a contracted health centre, the doctor holding the Fund's code. The worker comes with acute low-back pain, is
mobile, not pregnant and has no infectious disease, and is not in hospital. The doctor examines the worker and
finds the worker unfit for ten days; no specialist examines the worker. -/
def witness : Establishment :=
  { chosen := .doctorOfMedicine, contracted := true, fundCode := true, documentsSuffice := false,
    deemedCase := false }

theorem collide : Collide rulebookBasis lawBasis witness := by
  refine ⟨⟨⟨rfl, rfl⟩, ?_⟩, ⟨trivial, ?_⟩, .chosenDoctorExam, Or.inl rfl, ?_⟩
  · intro e he
    simp only [rulebookBasis, List.mem_cons, List.mem_nil_iff, or_false] at he
    subst he; simp [deemedRulebook, witness]
  · intro e he
    simp only [lawBasis, List.mem_cons, List.mem_nil_iff, or_false] at he
    subst he; simp [deemedLaw, witness]
  · intro h
    rcases h with h | ⟨_, h, _⟩ | ⟨h, _⟩
    · exact Basis.noConfusion h
    · exact Bool.noConfusion h
    · exact Basis.noConfusion h

/-- Where the chosen doctor is a specialist (of any branch), the two never collide on the reading of the law used
here: the collision is confined to chosen doctors without specialisation. -/
theorem no_collision_with_specialist (e : Establishment) (hs : e.chosen.isSpecialist = true) :
    ¬ Collide rulebookBasis lawBasis e := by
  intro ⟨⟨⟨hc, _⟩, _⟩, _, b, hb, hno⟩
  apply hno
  rcases hb with hb | hb
  · exact Or.inr (Or.inl ⟨hb, hs, hc⟩)
  · exact Or.inl hb

/-- The witness in words: a worker registered with a non-specialist doctor of medicine who leads a family medicine
team in a contracted health centre is found unfit for ten days on that doctor's own examination and finding. The
rulebook allows the incapacity to be established on that basis (čl. 5 st. 1: the chosen doctor's examination and
finding, the chosen doctor including a doctor of medicine, čl. 2 st. 1). The law requires the examination and
finding of a doctor of medicine 'odgovarajuće grane specijalnosti' (čl. 76 st. 1), which a doctor without
specialisation is not on any reading; documents alone do not suffice for this worker, and no case of čl. 74 st. 6
applies. The rulebook allows what the law excludes. It is a bylaw of the law; neither yields to the other, and
specialis and posterior do not reach across ranks: the collision is genuine. -/
theorem conflict : GenuineConflict rulebookBasis lawBasis :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (s : Establishment) (ha : lawBasis.applies s) (hb : rulebookBasis.applies s) :
    Prevails lawBasis rulebookBasis s :=
  (superior_beats_posterior (a := lawBasis) (b := rulebookBasis) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0159
