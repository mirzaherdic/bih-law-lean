import BihLaw.Defeasible

/-!
# BIH-1785, cross-check (MH-1585)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

In Kanton Sarajevo the Ministry's decision on a new research institute 'dozvoljava početak rada' (law, čl. 19
st. 6). The rulebook on the Register lets the institute begin only 'nakon izvršenog upisa u Registar' (čl. 3
st. 4), which needs a further decision (st. 3).
-/

namespace BihLaw.Findings.Bih1785CrossCheck

/-- The bodies that do research, as the law sorts them (čl. 15, čl. 16 st. 1 and 2). -/
inductive Body where
  /-- 'novoosnovani naučnoistraživački institut kao ustanova' -/
  | newInstitute
  /-- an institute founded before the law entered into force (čl. 37 st. 11) -/
  | olderInstitute
  /-- an institute as an organisational unit of a higher education institution (čl. 16 st. 1) -/
  | universityUnit
  deriving DecidableEq

/-- An institute and where its founding stands. -/
structure Case where
  body : Body
  /-- it is founded in the area of Kanton Sarajevo -/
  inKantonSarajevo : Bool
  /-- its founding began under the earlier rules, which then govern it to the end (čl. 37 st. 4) -/
  begunUnderEarlierLaw : Bool
  /-- entered in the court register of institutions (decree-law on institutions, čl. 46 st. 1), by which it becomes
  a legal person (st. 3) -/
  inCourtRegister : Bool
  /-- the expert commission carried out the check and reported to the minister (čl. 19 st. 6) -/
  commissionReported : Bool
  /-- the Ministry issued the decision that the conditions are met, by which the start of work is allowed
  (čl. 19 st. 6 and 7) -/
  startDecision : Bool
  /-- the Ministry issued the 'posebno rješenje o upisu u Registar' (rulebook, čl. 3 st. 3) -/
  entryDecision : Bool
  /-- the entry in the Register was made -/
  entered : Bool

/-- What the institute does now. -/
inductive Conduct where
  | startsWork
  | waits
  deriving DecidableEq

def law (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o naučnoistraživačkoj djelatnosti",
    gazette := "Službene novine Kantona Sarajevo 26/16", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Pravilnik o postupku upisa i brisanja naučnoistraživačkog instituta kao ustanove iz Registra naučnoistraživačkih subjekata na području Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 22/22", article }

/-- A new institute as an institution, under the law of 26/16. -/
def Governed (s : Case) : Prop :=
  s.body = .newInstitute ∧ s.inKantonSarajevo = true ∧ s.begunUnderEarlierLaw = false

/-- čl. 19 st. 6: the commission 'podnosi izvještaj … sa mišljenjem o ispunjenosti propisanih uslova … i prijedlogom
u odnosu na donošenje rješenja kojim se novoosnovanom naučnoistraživačkom institutu kao ustanovi dozvoljava početak
rada'. The decision itself allows the start. st. 7 makes the entry follow from it ('Na osnovu rješenja o ispunjenosti
uslova za početak rada … upisuje se u Registar') and ties no right to the entry.

čl. 15 tač. c: research is done by 'naučnoistraživački instituti kao ustanove registrovani na području Kantona'.
Read as the registration every institution has, in the court register: tač. b says 'registrovane na području
Kantona' of universities, which čl. 19 st. 7 does not enter, and tač. d, where the Register is meant, says
'upisano u Registar iz člana 19. stav (7)'. The other reading is `lawIfRegisterMeant`.

The decree-law on institutions agrees: work may not begin until the supervising organ 'rješenjem ne utvrdi da su
ispunjeni uslovi' (čl. 9); rights come from entry in a special register only where a law says so (čl. 51 st. 1). -/
def startAllowed : Norm Case Conduct :=
  { source := law "čl. 19 st. 6, st. 7, čl. 15 tač. c"
    enacted := 20160708
    scope := fun s => Governed s ∧ s.inCourtRegister = true ∧ s.commissionReported = true ∧ s.startDecision = true
    deontic := .permission fun _ c => c = .startsWork }

/-- čl. 3 st. 3: 'Ministarstvo donosi posebno rješenje o upisu u Registar.' st. 4: 'Naučnoistraživački institut kao
ustanova može početi sa radom nakon izvršenog upisa u Registar.' It may start after the entry, so not before.
The law authorises the rulebook for the procedure of entry and 'ostala pitanja bitna za postupak osnivanja i daljnji
rad' (čl. 19 st. 8); that is no clause by which the law gives way to it, so no `yields`. -/
def onlyAfterEntry : Norm Case Conduct :=
  { source := rulebook "čl. 3 st. 3, 4"
    enacted := 20220602
    scope := Governed
    deontic := .duty fun s c => c = .startsWork → s.entryDecision = true ∧ s.entered = true }

/-- A new institute with its court entry and the Ministry's decision, not yet entered in the Register. -/
def waiting : Case :=
  { body := .newInstitute, inKantonSarajevo := true, begunUnderEarlierLaw := false, inCourtRegister := true,
    commissionReported := true, startDecision := true, entryDecision := false, entered := false }

/-- `waiting` holds the decision that allows the start (law, čl. 19 st. 6), so it may begin work; without the entry
the rulebook (čl. 3 st. 4) forbids it. The ranks differ, so neither the later nor the more special rule settles it. -/
theorem conflict : GenuineConflict startAllowed onlyAfterEntry := by
  refine ⟨waiting, ⟨?_, ?_, .startsWork, rfl, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, rfl, rfl, rfl⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩
  · exact fun h => absurd (h rfl).1 (by decide)
  · exact unsettled_of_rank_ne (by decide) id id

/-! ## Controls: what the finding rests on -/

/-- Once the entry is made nothing collides: the conflict is about the time between the two decisions. -/
theorem no_collision_after_entry (s : Case) (h1 : s.entryDecision = true) (h2 : s.entered = true) :
    ¬ Collide startAllowed onlyAfterEntry s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => ⟨h1, h2⟩

/-- The other reading of čl. 15 tač. c: 'registrovani' means entered in the Register of čl. 19 st. 7. -/
def lawIfRegisterMeant : Norm Case Conduct :=
  { startAllowed with
    scope := fun s => startAllowed.scope s ∧ s.entryDecision = true ∧ s.entered = true }

/-- On that reading the law itself asks for the entry and the rulebook only repeats it. -/
theorem no_conflict_if_register_meant : ¬ GenuineConflict lawIfRegisterMeant onlyAfterEntry :=
  fun ⟨_, ⟨ha, _, _, _, hn⟩, _⟩ => hn fun _ => ha.1.2

end BihLaw.Findings.Bih1785CrossCheck
