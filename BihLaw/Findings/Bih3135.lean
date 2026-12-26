import BihLaw.Defeasible

/-!
# BIH-3135: citizenship a child acquired without the conditions for children: may be withdrawn (Zakon o državljanstvu RS čl. 26 tač. v with čl. 15) vs not among the grounds of withdrawal (Zakon o državljanstvu BiH čl. 23)

Formalized in MH-2166. "RL": Zakon o državljanstvu Republike Srpske (Službeni glasnik Republike Srpske 59/14). "SL": Zakon o državljanstvu Bosne i
Hercegovine (official consolidated text, Službeni glasnik BiH 22/16).

* RL čl. 26: 'Državljanstvo Republike Srpske može biti oduzeto u sljedećim slučajevima: … v) ako je državljanstvo Republike Srpske stečeno nakon stupanja
  na snagu ovog zakona, a nisu ispunjeni uslovi iz čl. 11, 12, 13, 15, 16. i 28. ovog zakona.'
* RL čl. 15 st. 1: a child under 18 acquires the citizenship if a) both parents acquired it by naturalisation, b) one did and the child has an approved
  temporary or permanent stay in Republika Srpska, or v) one did, the other has no or no known citizenship, and the child lives permanently abroad.
  St. 2: 'Ako je dijete navršilo 14 godina života, za sticanje državljanstva potreban je njegov pristanak.'
* SL čl. 23: 'Državljanstvo BiH može biti oduzeto u slijedećim slučajevima: a) … pomoću prevare, lažnih informacija ili skrivanjem bilo koje relevantne
  činjenice …, b) … dobrovoljnu službu u stranim vojnim snagama …, c) kada je državljanstvo BiH stečeno nakon stupanja na snagu ovog zakona, bez ispunjenja uslova
  iz čl. 9. i 10. d) [to f): convictions that seriously harm the vital interests of BiH]'. The child acquires under čl. 11.
* The two citizenships: RL čl. 2 st. 2 and SL čl. 27: who loses that of Republika Srpska and does not acquire that of the Federation loses that of BiH.

**The list of SL čl. 23 is read as closed**: withdrawal is possible 'u slijedećim slučajevima', and no other provision of SL adds a case.

**Does tač. c reach the child?** Čl. 11 speaks of 'naturalizacijom', but gives the child a right with one condition, the stay in BiH, and does not ask for those of
čl. 9 or 10. If tač. c were applied to children, every child naturalised under čl. 11 could lose its citizenship, since none is 18 (čl. 9 st. 1 tač. a). So it is
read as reaching those who acquire under čl. 9 and 10 (and, through them, čl. 12 to 14, which take over conditions of čl. 9). The reading not taken is
`no_collision_if_tac_c_reaches_children`.

**Priority.** Different legal orders. SL čl. 1 st. 2 asks entity laws to agree with it: it says what RL must be, not that a rule of RL gives way in a case.
-/

namespace BihLaw.Findings.Bih3135

open BihLaw

/-- A person who, as a child under 18, was granted the citizenship of Republika Srpska and BiH as the child of a naturalised parent (RL čl. 15, SL čl. 11). -/
structure Child where
  /-- both parents had acquired the citizenship by naturalisation (RL čl. 15 st. 1 tač. a) -/
  bothParentsNaturalised : Bool
  /-- approved temporary or permanent stay in Republika Srpska at the time (tač. b) -/
  stay : Bool
  /-- the other parent has no or no known citizenship, and the child lives permanently abroad (tač. v) -/
  otherParentStatelessAndAbroad : Bool
  /-- 14 or older at the time, and did not consent (st. 2) -/
  consentMissing : Bool
  /-- acquired after RL (and so after SL) entered into force -/
  afterLaw : Bool
  /-- has another citizenship, so that withdrawal leaves nobody stateless -/
  otherCitizenship : Bool
  /-- has or acquires the citizenship of the Federation -/
  federation : Bool
  /-- fraud, false information or a hidden relevant fact (SL čl. 23 tač. a) -/
  fraud : Bool
  /-- voluntary service in foreign forces against a legal ban (SL čl. 23 tač. b) -/
  foreignService : Bool
  /-- a conviction under SL čl. 23 tač. d, e or f -/
  conviction : Bool
  deriving Repr

inductive Outcome where
  /-- the citizenship of Republika Srpska is withdrawn -/
  | withdrawn
  | kept
  deriving DecidableEq, Repr

/-- RL čl. 15 (above). -/
def Child.meetsArticle15 (s : Child) : Prop :=
  (s.bothParentsNaturalised = true ∨ s.stay = true ∨ s.otherParentStatelessAndAbroad = true) ∧ s.consentMissing = false

/-- RL čl. 2 st. 2, SL čl. 27: the withdrawal takes the citizenship of BiH too. -/
def losesBih (s : Child) (o : Outcome) : Prop := o = .withdrawn ∧ s.federation = false

def entityLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

/-- RL čl. 26 tač. v (above) for a child of čl. 15. Conditions: acquired after RL entered into force; the conditions of čl. 15 not met. Exception, RL čl. 18:
'Državljanstvo ne može prestati ako bi lice koje je u pitanju time ostalo bez državljanstva, osim u slučaju utvrđenom članom 26. tačka a)'. Allowed: withdrawal. -/
def mayWithdraw : Norm Child Outcome :=
  { source := entityLaw "čl. 26 tač. v"
    scope := fun s => s.afterLaw = true ∧ ¬ s.meetsArticle15
    exceptions := [{ source := entityLaw "čl. 18", holds := fun s => s.otherCitizenship = false }]
    deontic := .permission fun _ o => o = .withdrawn }

/-- SL čl. 23 (above), with `tacC` for the children tač. c reaches. Compliant: the citizenship of BiH is lost by withdrawal only on a listed ground. -/
def onlyListedWith (tacC : Child → Prop) : Norm Child Outcome :=
  { source := stateLaw "čl. 23"
    scope := fun _ => True
    deontic := .duty fun s o => losesBih s o → s.fraud = true ∨ s.foreignService = true ∨ tacC s ∨ s.conviction = true }

/-- As read: tač. c does not reach a child who acquired under čl. 11. -/
def onlyListed : Norm Child Outcome := onlyListedWith fun _ => False

/-- One parent naturalised, the other a foreigner; no permit to stay, which nobody hid; the child is also a citizen of Turkey. -/
def witness : Child :=
  { bothParentsNaturalised := false, stay := false, otherParentStatelessAndAbroad := false, consentMissing := false, afterLaw := true,
    otherCitizenship := true, federation := false, fraud := false, foreignService := false, conviction := false }

theorem not_meets : ¬ witness.meetsArticle15 := by
  intro h
  rcases h.1 with h | h | h <;> exact Bool.noConfusion h

/-- The witness in words: a boy was granted citizenship as the child of a naturalised father; his mother is a foreigner. He had no permit to stay, and the
authorities overlooked it though the application showed it. RL lets his citizenship of Republika Srpska be withdrawn, and that of BiH ends with it; SL
has no ground for that. -/
theorem conflict : GenuineConflict mayWithdraw onlyListed := by
  refine ⟨witness, ⟨⟨⟨rfl, not_meets⟩, ?_⟩, Norm.applies_of_no_exceptions rfl trivial, .withdrawn, rfl, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e he hh
    cases he with
    | head => exact Bool.noConfusion hh
    | tail _ h' => cases h'
  · intro h
    rcases h ⟨rfl, rfl⟩ with h | h | h | h
    · exact Bool.noConfusion h
    · exact Bool.noConfusion h
    · exact h
    · exact Bool.noConfusion h

/-- Control, the reading not taken: if tač. c reached children too, both laws would allow the withdrawal. -/
theorem no_collision_if_tac_c_reaches_children (s : Child) : ¬ Collide mayWithdraw (onlyListedWith fun s => s.afterLaw = true) s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => Or.inr (Or.inr (Or.inl ha.1.1))

/-- Control: who has the citizenship of the Federation keeps that of BiH, and nothing collides. -/
theorem no_collision_with_federation (s : Child) (h : s.federation = true) : ¬ Collide mayWithdraw onlyListed s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun hl => Bool.noConfusion (h.symm.trans hl.2)

end BihLaw.Findings.Bih3135
