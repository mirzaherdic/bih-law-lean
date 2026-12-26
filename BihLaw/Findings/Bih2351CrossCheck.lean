import BihLaw.Defeasible

/-!
# BIH-2351, cross-check (MH-2170)

Second formalization, written from the claim and the articles in `corpus/` only.

Čl. 9 st. 1 tač. i of the law on citizenship is met in either of two ways: a secured constant source of income, 'ili' a
reliable proof of financial resources for one's own support. Čl. 6 of the evidence rulebook repeats both ways and then lets
the foreigner prove them only by a certificate of permanent employment, by proof of a pension, or by proof of other
'stalni' sources of income. Someone who lives on savings has the second and none of the three papers.

Čl. 49 of the law lets the ministry make precise the evidence of the conditions; it does not let it drop one of the two ways.
Whether a given proof is 'pouzdan' is for the authority to say: an open term, so the conflict exists if it finds it reliable.
The list of čl. 6 is read as complete: it closes with a general item ('drugim stalnim izvorima prihoda') and names no other
paper. `no_conflict_if_list_open` is the other reading.
-/

namespace BihLaw.Findings.Bih2351CrossCheck

/-- An applicant for naturalisation under čl. 9 and what he or she lives on. -/
structure Situation where
  /-- 'Stranac koji je podnio zahtjev za sticanje državljanstva BiH' by naturalisation. -/
  foreignerApplied : Bool
  /-- A person čl. 12 (refugees, stateless persons) frees from tač. i. -/
  freedByArticle12 : Bool
  /-- 'potvrda o radnom odnosu na neodređeno vrijeme i visini plaće'. -/
  permanentJob : Bool
  /-- 'dokaz o visini penzije'. -/
  pension : Bool
  /-- 'dokaz o drugim stalnim izvorima prihoda'. -/
  otherConstantIncome : Bool
  /-- A constant income is enough to live on ('u iznosu koji omogućava egzistenciju'). -/
  incomeSuffices : Bool
  /-- Money in a bank, in fening, shown by the bank's certificate. -/
  savings : Nat

/-- What the authority does with tač. i. -/
structure Conduct where
  /-- It takes the condition as proved. -/
  acceptsAsProved : Bool

def lawSource : Source :=
  { jurisdiction := .state
    rank := .law
    act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article := "čl. 9 st. 1 tač. i" }

def reliableProof : OpenTerm Situation :=
  { term := "pouzdan dokaz o finansijskim izvorima za sopstveno izdržavanje"
    source := lawSource
    decidedBy := "the authority of the entity that decides on the application (čl. 31 st. 2)"
    why := "The law gives no amount and no kind of paper; whether a proof is reliable and the resources are enough is judged in the case." }

/-- One of the three papers of čl. 6. -/
def HasListedProof (s : Situation) : Prop :=
  s.permanentJob = true ∨ s.pension = true ∨ s.otherConstantIncome = true

/-- Both provisions are on applicants who must meet tač. i. -/
def Governed (s : Situation) : Prop := s.foreignerApplied = true ∧ s.freedByArticle12 = false

/-- Čl. 9 st. 1 tač. i: 'da ima osiguran stalni izvor prihoda u iznosu koji omogućava egzistenciju ili da je u stanju da osigura
pouzdan dokaz o finansijskim izvorima za sopstveno izdržavanje'. The authority may take the condition as met in either way. -/
def law : Norm Situation Conduct :=
  { source := lawSource
    scope := Governed
    deontic := .permission fun s c =>
      c.acceptsAsProved = true ∧ ((HasListedProof s ∧ s.incomeSuffices = true) ∨ reliableProof.Holds s) }

/-- Čl. 6: 'Dokaz da ima osiguran stalni izvor prihoda u iznosu koji omogućava egzistenciju ili da je u stanju da osigura
pouzdan dokaz o finansijskim izvorima za sopstveno izdržavanje, stranac osigurava potvrdom o radnom odnosu na neodređeno
vrijeme i visini plaće, ili dokazom o visini penzije, ili dokazom o drugim stalnim izvorima prihoda.' With `complete`, no other
paper proves the condition. -/
def rulebook (complete : Prop) : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .state
        rank := .bylaw
        act := "Pravilnik o preciziranju dokaza o ispunjavanju uvjeta za sticanje državljanstva Bosne i Hercegovine naturalizacijom i olakšanom naturalizacijom"
        gazette := "Službeni glasnik BiH 7/14"
        article := "čl. 6" }
    enacted := 20140129
    scope := Governed
    deontic := .duty fun s c => complete → c.acceptsAsProved = true → HasListedProof s }

/-- No job, no pension, no other constant income; 200.000 KM in a bank. -/
def witness : Situation :=
  { foreignerApplied := true
    freedByArticle12 := false
    permanentJob := false
    pension := false
    otherConstantIncome := false
    incomeSuffices := false
    savings := 20000000 }

/-- A foreigner with no job, pension or other constant income has 200.000 KM in a bank and shows the bank's certificate. If the
authority finds this a reliable proof of the resources, the law lets it take the condition as met. The rulebook does not: savings
are no 'stalni izvor prihoda', and none of its three papers exists. A bylaw against the law it implements: nothing settles it. -/
theorem conflict (h : Determined [reliableProof] witness) : GenuineConflict law (rulebook True) := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ⟨true⟩, ⟨rfl, Or.inr (h _ (List.mem_singleton.2 rfl))⟩, ?_⟩, ?_⟩
  · intro e he; cases he
  · intro e he; cases he
  · intro hd
    have := hd trivial rfl
    simp [HasListedProof, witness] at this
  · exact unsettled_of_rank_ne (by simp [law, rulebook, lawSource]) (fun h => h) (fun h => h)

/-- Control: if the list of čl. 6 were only of examples, it would exclude no proof and nothing would collide. -/
theorem no_conflict_if_list_open : ¬ GenuineConflict law (rulebook False) := by
  rintro ⟨_, ⟨_, _, _, _, hn⟩, _⟩
  exact hn fun h => h.elim

end BihLaw.Findings.Bih2351CrossCheck
