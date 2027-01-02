import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3288: a private practice that no longer meets the rulebook's conditions: the minister rules that it has ceased 'po sili zakona' (FBiH private practice rulebook 104/13 čl. 63 st. 2) vs the minister 'može' end the approval (FBiH Zakon o zdravstvenoj zaštiti čl. 176 st. 2 tač. 1)

Formalized in MH-3121.

Rulebook (Službene novine Federacije BiH 104/13, 16/14, 66/15, 1/26):
* čl. 63 st. 1: where 'nastanu promjene u vezi ispunjavanja uvjeta na osnovu kojih je izdato rješenje', the holder reports them
  within 30 days.
* st. 2: 'U slučaju iz stava (1) ovog člana privatnoj praksi odnosno grupnoj privatnoj praksi koji više ne ispunjavaju uvjete
  utvrđene ovim pravilnikom, kantonalni ministar donosi rješenje kojim se utvrđuje prestanak rada privatne prakse odnosno grupne
  privatne prakse, po sili zakona.'
* čl. 62 st. 2: a practice 'može prestati sa radom saglasno čl. 174, 175. i 176. Zakona'.
* čl. 35 st. 1: the equipment a doctor's surgery 'mora imati', the sterilizer among it. Čl. 65: pharmacies and surgeries with
  haemodialysis have rulebooks of their own.

Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13):
* čl. 175 st. 1: 'Pravo na obavljanje privatne prakse po sili zakona prestaje ako lice koje ima odobrenje za rad: …', seven
  grounds, among them '6. izgubi pravo raspolaganja prostorom, odnosno odgovarajućom medicinsko-tehničkom opremom'.
* čl. 176 st. 1: 'Nadležni kantonalni ministar donosi rješenje o prestanku odobrenja …, ako se utvrđeni nedostaci u obavljanju
  poslova ne otklone u roku određenom rješenjem nadležnog organa.'
* čl. 176 st. 2: 'Nadležni kantonalni ministar može donijeti rješenje o prestanku odobrenja … ako: 1) ne ispunjava uslove za
  obavljanje privatne prakse utvrđene ovim zakonom i propisima donijetim na osnovu ovog zakona'.

**'Može' (`Power`).** Taken: a choice; the minister may also leave the approval in force. St. 1 of the same article writes
'donosi' where the minister has none. If 'može' only named the competent body, nothing would collide
(`no_collision_if_only_competence`).

**How far čl. 63 st. 2 reaches (`Reach`).** Taken: every practice that no longer meets the rulebook's conditions, as it says. Against
it: 'po sili zakona' and čl. 62 st. 2 may send back to the cases in which the law itself ends the right. Then it adds nothing to
čl. 175 and nothing collides (`no_collision_if_only_cases_of_law`). That reading leaves the rulebook's own condition ('uvjete
utvrđene ovim pravilnikom') without effect, since čl. 175 names no condition of the rulebook.

The grounds of čl. 175 and the case of čl. 176 st. 1 are written as exceptions of the minister's choice. Čl. 175 st. 1 tač. 6 is
about losing the right to dispose of the equipment, not about an item that wears out: the witness still has that right.

Priority: a law and a rulebook issued under it (čl. 165 st. 2), one legal order, no clause between them: *lex superior* names the law
and does not settle.
-/

namespace BihLaw.Findings.Bih3288

open BihLaw

/-- An approved private practice in which something has changed. -/
structure Practice where
  /-- A pharmacy or a surgery with haemodialysis (rulebook čl. 65). -/
  otherRulebook : Bool
  /-- A group practice; čl. 176 st. 2 speaks of the single 'zdravstveni radnik'. -/
  group : Bool
  /-- A change after the ruling in what it was based on (čl. 63 st. 1). -/
  changed : Bool
  /-- It meets all conditions the rulebook sets. -/
  meetsRulebook : Bool
  /-- One of the seven grounds of čl. 175 st. 1. -/
  endedByLaw : Bool
  /-- Defects found were not remedied within the time a ruling set (čl. 176 st. 1). -/
  deadlineMissed : Bool
  deriving DecidableEq, Repr

/-- What the minister does. -/
inductive Act where
  /-- A ruling that ends the practice. -/
  | endPractice
  /-- The approval stays in force, for instance while the holder replaces the equipment. -/
  | leaveInForce
  deriving DecidableEq, Repr

inductive Power where
  | choice
  | onlyCompetence
  deriving DecidableEq, Repr

inductive Reach where
  | allRulebookConditions
  | onlyCasesOfLaw
  deriving DecidableEq, Repr

/-- Rulebook čl. 63 st. 2 (quoted above).

Conditions encoded: not one of the practices of čl. 65; a change of st. 1; the rulebook's conditions no longer met; on
`.onlyCasesOfLaw` also a ground of čl. 175. Single and group practices alike. Compliant: the ruling that ends the practice. -/
def rulebook (r : Reach) : Norm Practice Act :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Pravilnik o uvjetima za obavljanje privatne prakse, grupne privatne prakse, kao i uvjetima za obavljanje privatne prakse na osnovu posebnog ugovora sa zdravstvenom ustanovom",
        gazette := "Službene novine Federacije BiH 104/13, 16/14, 66/15, 1/26", article := "čl. 63 st. 2" }
    enacted := 20140107
    scope := fun p => p.otherRulebook = false ∧ p.changed = true ∧ p.meetsRulebook = false ∧
      (r = .onlyCasesOfLaw → p.endedByLaw = true)
    deontic := .duty fun _ c => c = .endPractice }

/-- Law čl. 175 st. 1: the right ends by force of law. -/
def endedByLaw : Exception Practice :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
        gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 175 st. 1" }
    holds := fun p => p.endedByLaw = true }

/-- Law čl. 176 st. 1: defects not remedied in time, where the minister must end the approval. -/
def deadlineMissed : Exception Practice :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
        gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 176 st. 1" }
    holds := fun p => p.deadlineMissed = true }

/-- Law čl. 176 st. 2 tač. 1 (quoted above).

Conditions encoded: a health worker's own practice that does not meet the conditions of the bylaws issued under the law, such as the
rulebook; the two exceptions. Allows ending the approval and, on `.choice`, leaving it in force. -/
def law (w : Power) : Norm Practice Act :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
        gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 176 st. 2 tač. 1" }
    enacted := 20100810
    scope := fun p => p.group = false ∧ p.meetsRulebook = false
    exceptions := [endedByLaw, deadlineMissed]
    deontic := .permission fun _ c => c = .endPractice ∨ w = .choice }

/-- Witness: a doctor's surgery whose sterilizer broke down; no time has been set and no ground of čl. 175 exists. -/
def witness : Practice :=
  { otherRulebook := false, group := false, changed := true, meetsRulebook := false, endedByLaw := false,
    deadlineMissed := false }

theorem law_applies (w : Power) : (law w).applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he h
  rcases List.mem_cons.1 he with rfl | he
  · exact Bool.noConfusion h
  · rcases List.mem_cons.1 he with rfl | he
    · exact Bool.noConfusion h
    · cases he

/-- The sterilizer of a doctor's surgery breaks down for good; the doctor reports it and wants to buy a new one within a month. The
surgery lacks equipment of čl. 35, so under the rulebook the minister has to rule that the practice has ceased. The law lets the
minister leave the approval in force. A bylaw against its law, with no clause between them: genuine. -/
theorem conflict : GenuineConflict (law .choice) (rulebook .allRulebookConditions) :=
  ⟨witness, ⟨law_applies _, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, fun h => Reach.noConfusion h⟩,
    .leaveInForce, Or.inr rfl, fun h => Act.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if 'može' only names the competent body, nothing collides. -/
theorem no_collision_if_only_competence (r : Reach) (p : Practice) :
    ¬ Collide (law .onlyCompetence) (rulebook r) p :=
  fun ⟨_, _, _, hp, hn⟩ => hp.elim hn (fun h => Power.noConfusion h)

/-- Control: if čl. 63 st. 2 reaches only the cases in which the law ends the right, nothing collides. -/
theorem no_collision_if_only_cases_of_law (w : Power) (p : Practice) :
    ¬ Collide (law w) (rulebook .onlyCasesOfLaw) p :=
  fun ⟨hl, hr, _⟩ => hl.2 endedByLaw (List.mem_cons_self ..) (hr.1.2.2.2 rfl)

/-- Control: once a time to remedy the defects has passed, the law too has the minister end the approval. -/
theorem no_collision_after_deadline (w : Power) (r : Reach) (p : Practice) (h : p.deadlineMissed = true) :
    ¬ Collide (law w) (rulebook r) p :=
  fun ⟨hl, _⟩ => hl.2 deadlineMissed (List.mem_cons_of_mem _ (List.mem_cons_self ..)) h

end BihLaw.Findings.Bih3288
