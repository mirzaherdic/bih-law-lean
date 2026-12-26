import BihLaw.Defeasible

/-!
# BIH-2030, cross-check (MH-1803)

Independent second formalization, written from the claim and the text of the Statute of Brčko
District (17/08, 39/09, consolidated text of 14 January 2010, 40/26) without opening the first one.

Čl. 77 st. 3 lets the Assembly cancel a contract of the former municipal authorities "postupajući
prema odluci donesenoj u skladu s članom 33(2)", that is, with three fifths of all elected
deputies. Čl. 33 st. 3 says that "odluke donesene prema članu 77(3) ovog statuta zahtijevaju
tročetvrtinsku većinu glasova od ukupnog broja izabranih zastupnika".
-/

namespace BihLaw.Findings.Bih2030CrossCheck

/-- Who concluded the contract. Čl. 77 st. 3 reaches "općinske vlasti navedene u stavu 2 ovog
člana": the part of the municipality of Brčko in Republika Srpska and the administrative
arrangements of Brka and Ravne-Brčko. -/
inductive Party where
  | opcinaBrckoRS
  | brka
  | ravneBrcko
  | other
  deriving DecidableEq

/-- What an Assembly decision is about, as far as čl. 33 st. 3 and čl. 77 st. 3 tell apart. -/
inductive Subject where
  /-- "usvajanje, te izmjene i dopune ovog statuta" -/
  | statut
  /-- cancelling a contract or agreement -/
  | otkazUgovora
  | other
  deriving DecidableEq

/-- A matter before the Assembly. -/
structure Situation where
  subject : Subject
  concludedBy : Party
  /-- submitted to the mayor in the 30 days of čl. 77 st. 3; otherwise it already counts as cancelled -/
  submittedInTime : Bool
  /-- "Po preporuci gradonačelnika" -/
  mayorRecommends : Bool
  /-- deputies behind the initiative ("na inicijativu pet (5) zastupnika") -/
  initiators : Nat
  /-- "ukupan broj izabranih zastupnika" (31 when all seats are filled, čl. 23 st. 1) -/
  elected : Nat

/-- What the Assembly does: it adopts the proposed decision or not, on this vote. -/
structure Vote where
  adopted : Bool
  present : Nat
  votesFor : Nat

/-- Čl. 32 st. 1: "više od polovine ukupnog broja izabranih zastupnika" attend; and the votes for
come from deputies who attend. -/
def Regular (s : Situation) (v : Vote) : Prop :=
  s.elected < 2 * v.present ∧ v.present ≤ s.elected ∧ v.votesFor ≤ v.present

/-- Three fifths of all elected deputies (čl. 33 st. 2). -/
def ThreeFifths (s : Situation) (v : Vote) : Prop := 3 * s.elected ≤ 5 * v.votesFor

/-- Three quarters of all elected deputies (čl. 33 st. 3). -/
def ThreeQuarters (s : Situation) (v : Vote) : Prop := 3 * s.elected ≤ 4 * v.votesFor

/-- A cancellation under čl. 77 st. 3: a contract "koje su zaključile općinske vlasti navedene u
stavu 2", submitted in time ("Svaki ugovor ili sporazum koji se ne dostavi smatra se otkazanim"),
"Po preporuci gradonačelnika ili na inicijativu pet (5) zastupnika". -/
def Under77 (s : Situation) : Prop :=
  s.subject = .otkazUgovora ∧ s.concludedBy ≠ .other ∧ s.submittedInTime = true ∧
    (s.mayorRecommends = true ∨ 5 ≤ s.initiators)

def statut (article : String) : Source where
  jurisdiction := .brcko
  rank := .constitution
  act := "Statut Brčko distrikta Bosne i Hercegovine"
  gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09 (prečišćeni tekst Stručne službe Skupštine, 14. 1. 2010.), 40/26 (Amandman I)"
  article := article

/-- Čl. 77 st. 3 with čl. 33 st. 2: "Po preporuci gradonačelnika ili na inicijativu pet (5)
zastupnika, Skupština može, postupajući prema odluci donesenoj u skladu s članom 33(2) ovog
statuta, otkazati bilo koje od ovih ugovora ili sporazuma"; čl. 33 st. 2: "tropetinskom većinom
glasova od ukupnog broja izabranih zastupnika". Čl. 33a st. 1 adds the votes of the constituent
peoples only for its own list, which has st. 2 (a) and (b) of čl. 33 and not čl. 77. -/
def mayCancel : Permission Situation Vote where
  source := statut "čl. 77 st. 3 u vezi s čl. 33 st. 2"
  applies := Under77
  allows s v := v.adopted = true ∧ Regular s v ∧ ThreeFifths s v

/-- Čl. 33 st. 3, second limb: "odluke donesene prema članu 77(3) ovog statuta zahtijevaju
tročetvrtinsku većinu glasova od ukupnog broja izabranih zastupnika". Its other limb, the Statute
itself, is a different fact and is compared apart (`whole`, below). -/
def threeQuarters : Duty Situation Vote where
  source := statut "čl. 33 st. 3"
  applies := Under77
  compliant s v := v.adopted = true → Regular s v ∧ ThreeQuarters s v

/-- All 31 deputies are elected and present; the mayor recommends cancelling a contract of the
Brka arrangement that was submitted in time. -/
def witness : Situation where
  subject := .otkazUgovora
  concludedBy := .brka
  submittedInTime := true
  mayorRecommends := true
  initiators := 0
  elected := 31

theorem witness_under77 : Under77 witness := by
  refine ⟨rfl, ?_, rfl, Or.inl rfl⟩
  intro h; cases h

/-- 20 of the 31 deputies vote to cancel. -/
def twentyVotes : Vote := ⟨true, 31, 20⟩

theorem collide : Collide mayCancel.toNorm threeQuarters.toNorm witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl witness_under77,
    Norm.applies_of_no_exceptions rfl witness_under77, twentyVotes, ?_, ?_⟩
  · refine ⟨rfl, ⟨?_, ?_, ?_⟩, ?_⟩ <;>
      simp [twentyVotes, witness, ThreeFifths]
  · intro h
    have h2 := (h rfl).2
    simp [ThreeQuarters, twentyVotes, witness] at h2

/-- With 31 elected deputies, 20 vote to cancel a contract of the former Brka arrangement on the
mayor's recommendation. That is over three fifths (19), so čl. 77 st. 3 with čl. 33 st. 2 lets the
Assembly cancel; it is under three quarters (24), so čl. 33 st. 3 does not. Both speak of the same
decisions, in one act, and neither gives way to the other. -/
theorem conflict : GenuineConflict mayCancel.toNorm threeQuarters.toNorm :=
  ⟨witness, collide, unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- Read as two minimums only, the majorities can both be met (24 votes): the conflict is that
čl. 77 st. 3 lets three fifths suffice, not that no vote satisfies both. -/
theorem both_met_by_24 :
    ThreeFifths witness ⟨true, 31, 24⟩ ∧ ThreeQuarters witness ⟨true, 31, 24⟩ := by
  simp [ThreeFifths, ThreeQuarters, witness]

/-- Čl. 33 st. 3 with both limbs taken as one condition. -/
def whole : Duty Situation Vote :=
  { threeQuarters with applies := fun s => s.subject = .statut ∨ Under77 s }

/-- The reading not taken: with both limbs as one condition, čl. 77 st. 3 would be narrower and
prevail as *lex specialis*. -/
theorem settled_if_whole : Settled mayCancel.toNorm whole.toNorm := by
  refine settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr h, { witness with subject := .statut }, Or.inl rfl, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  intro h; cases h.1

/-- Why it is not taken: the second limb covers exactly the decisions of čl. 77 st. 3, so that
priority would leave it no case at all. -/
theorem limb_would_be_empty (s : Situation) :
    ¬ (threeQuarters.applies s ∧ ¬ mayCancel.applies s) :=
  fun h => h.2 h.1

end BihLaw.Findings.Bih2030CrossCheck
