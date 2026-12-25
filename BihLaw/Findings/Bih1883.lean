import BihLaw.Defeasible

/-!
# BIH-1883: fingerprints of a child under twelve: not taken (state Zakon o putnim ispravama čl. 19c st. 4) vs taken until the exemption starts to apply (Agency instruction 83/13 čl. 2 st. 1, 7 st. 2)

Formalized in MH-1383. Law ("ZPI"): Službeni glasnik BiH 4/97 to 60/13. Čl. 19c was written by 60/13 čl. 9; 60/13 čl. 15: 'Ovaj Zakon stupa na snagu osmog dana
od dana objavljivanja' (30. 7. 2013), so 7. 8. 2013, with no later day of application.

* ZPI čl. 19c st. 4: 'Otisci prstiju i potpis ne uzimaju se od djeteta do navršene 12. godine života.'
* Instruction čl. 2 st. 1: 'Prilikom podnošenja zahtjeva za izdavanje putne isprave, uzimaju se sljedeći biometrijski podaci podnosioca zahtjeva: 1) fotografija,
  2) otisci prstiju, 3) potpis.' In force 5. 11. 2013.
* Instruction čl. 7: '(1) Otisci prstiju i potpis ne uzimaju se od djeteta do navršene dvanaeste godine života. (2) Odredba iz stava (1) primjenjuje se po
  sticanju tehničkih uslova, odnosno po uvođenju novog obrasca knjižice putne isprave.'

**The general rule covers children meanwhile.** Čl. 7 is headed 'Izuzetak od pravila', and čl. 1 counts 'uzimanje biometrijskih podataka za maloljetna lica do
navršene dvanaeste (12) godine života' among the subjects. While the exception waits, the rule of čl. 2 st. 1 stands.

**Until when.** No act read says on which day the conditions were met. They were met by 12. 11. 2014 at the latest: the price rulebook 86/14 (čl. 6 st. 2) speaks
of passports 'nove generacije' issued before it took effect. So the condition is an open term, the theorem assumes that it was not yet met on the witness's day,
and today nothing collides (`no_collision_once_met`).

**Priority.** A bylaw against its law: *lex superior* names the law and does not settle.
-/

namespace BihLaw.Findings.Bih1883

open BihLaw

/-- An application for an electronic travel document. -/
structure Application where
  /-- age in completed years of the person the document is for -/
  age : Nat
  /-- the day of the application, `YYYYMMDD` -/
  day : Nat
  /-- prints cannot be taken for medical reasons that are not temporary -/
  medicalBar : Bool
  /-- a travel document or identity card was applied for in the last 36 months -/
  appliedBefore : Bool
  deriving Repr

/-- Whether the person's fingerprints are taken. -/
structure Taking where
  prints : Bool
  deriving Repr

def lawSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13", article := "čl. 19c st. 4" }

def instructionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Uputstvo o načinu uzimanja biometrijskih podataka u postupku izdavanja putnih isprava",
    gazette := "Službeni glasnik BiH 83/13", article }

/-- Instruction čl. 7 st. 2: from when its exemption applies. -/
def conditionsMet : OpenTerm Application :=
  { term := "po sticanju tehničkih uslova, odnosno po uvođenju novog obrasca knjižice putne isprave"
    source := instructionSource "čl. 7 st. 2"
    decidedBy := "the Agency for Identification Documents, Registers and Data Exchange and the Ministry of Civil Affairs, which introduce the booklet"
    why := "the instruction names no day, and no act read says when the conditions were met" }

/-- ZPI čl. 19c st. 4 (quoted above): a child who has not completed the twelfth year, from 7. 8. 2013. -/
def childExempt : Norm Application Taking :=
  { source := lawSource
    enacted := 20130807
    scope := fun a => a.age < 12 ∧ 20130807 ≤ a.day
    deontic := .duty fun _ t => t.prints = false }

/-- Instruction čl. 2 st. 1 (quoted above), from 5. 11. 2013. Exceptions: čl. 7 st. 1 once st. 2 lets it apply; čl. 2 st. 2 (stored data used); čl. 5 st. 4 (medical
reasons). -/
def generalRule : Norm Application Taking :=
  { source := instructionSource "čl. 2 st. 1"
    enacted := 20131105
    scope := fun a => 20131105 ≤ a.day
    exceptions :=
      [{ source := instructionSource "čl. 7", holds := fun a => a.age < 12 ∧ conditionsMet.Holds a },
       { source := instructionSource "čl. 2 st. 2", holds := fun a => a.appliedBefore = true },
       { source := instructionSource "čl. 5 st. 4", holds := fun a => a.medicalBar = true }]
    deontic := .duty fun _ t => t.prints = true }

/-- A first passport for a child of ten, applied for on 20 November 2013. -/
def witness : Application := { age := 10, day := 20131120, medicalBar := false, appliedBefore := false }

/-- The witness in words: on 20 November 2013 a parent applies for a first passport for a child of ten. The law forbids taking the child's fingerprints. The
instruction has them taken, if the new booklet had not been introduced by then (hypothesis). -/
theorem conflict (h : ¬ conditionsMet.Holds witness) : GenuineConflict childExempt generalRule := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide⟩, ⟨(by decide : 20131105 ≤ 20131120), ?_⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [generalRule, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl
    · exact fun hc => h hc.2
    · exact fun hc => Bool.noConfusion hc
    · exact fun hc => Bool.noConfusion hc
  · exact fun t ht => Bool.noConfusion (ht.1.symm.trans ht.2)

/-! ## Controls -/

/-- Once the conditions are met, the instruction exempts the child as the law does. -/
theorem no_collision_once_met (a : Application) (h : conditionsMet.Holds a) : ¬ Collide childExempt generalRule a :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self ..) ⟨hc.1.1.1, h⟩

/-- From twelve on the law has no exemption. -/
theorem no_collision_from_twelve (a : Application) (h : 12 ≤ a.age) : ¬ Collide childExempt generalRule a :=
  fun hc => Nat.not_lt.2 h hc.1.1.1

end BihLaw.Findings.Bih1883
