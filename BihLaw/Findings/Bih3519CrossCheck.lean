import BihLaw.Defeasible

/-!
# BIH-3519, cross-check (MH-2524)

Second formalization, made from the claim and the articles alone.

RS: a ruling cannot be appealed, but its instruction says it can. The party appeals, the appeal is rejected, and meanwhile the
30 days for a claim in an administrative dispute have passed. Закон о општем управном поступку čl. 198 st. 7 counts the time
for the claim from delivery of the ruling that rejected the appeal; Zakon o upravnim sporovima čl. 15 st. 2 counts it from
delivery of the administrative act, and čl. 22 st. 1 tač. 1 orders the court to reject a late claim.

The situations and the two forms of rule are general, since the Brčko laws have the same pair (BIH-3520).
-/

namespace BihLaw.Findings.Bih3519CrossCheck

/-- A claim filed with the court against an administrative act that is open to an administrative dispute (both provisions speak of
the time for starting one). Days are counted from a common day 0. Claims for silence of the authority (no act is delivered)
have their own article and are not situations here. -/
structure Claim where
  /-- The claimant is the party to whom the act was delivered ('stranci koja podnosi tužbu'), not a public attorney or
  ombudsman, who has a paragraph of their own. -/
  byServedParty : Bool
  /-- An appeal lies against the ruling. -/
  appealLies : Bool
  /-- The instruction in the ruling says that an appeal lies. -/
  toldAppealLies : Bool
  /-- The party lodged that appeal. -/
  appealed : Bool
  /-- It was because of the appeal that the party let the time for the claim pass ('i zbog toga propustila rok'). -/
  missedBecauseOfAppeal : Bool
  /-- The party had already started an administrative dispute before that. -/
  alreadyInDispute : Bool
  /-- The day the act was delivered. -/
  actDelivered : Nat
  /-- The day the ruling rejecting the appeal was delivered, if there is one. -/
  rejectionDelivered : Option Nat
  /-- The day the claim was filed. -/
  filed : Nat

/-- How the court treats the claim as to time. -/
inductive Treatment where
  | inTime
  | rejectedAsLate
  deriving DecidableEq, Repr

/-- What follows when 30 days run from `start`: a claim filed within them is in time, a later one is rejected. -/
def treatment (start filed : Nat) : Treatment :=
  if filed ≤ start + 30 then .inTime else .rejectedAsLate

/-- The rule on a wrong instruction to appeal, with every condition of the paragraph: no appeal lies; the party was told that it
may appeal; it appealed; it therefore missed the time for the claim, which has indeed passed; the appeal was rejected and that
ruling delivered; the party had not started a dispute before. The time then runs from delivery of the rejecting ruling. The
paragraph gives no length of its own ('ovaj rok'), so it is the 30 days of the law on administrative disputes. -/
def wrongInstruction (src : Source) (day : Nat) : Norm Claim Treatment where
  source := src
  enacted := day
  scope s := s.byServedParty = true ∧ s.appealLies = false ∧ s.toldAppealLies = true ∧ s.appealed = true ∧
    s.missedBecauseOfAppeal = true ∧ s.actDelivered + 30 < s.filed ∧ s.rejectionDelivered.isSome = true ∧
    s.alreadyInDispute = false
  deontic := .duty fun s c => ∀ r, s.rejectionDelivered = some r → c = treatment r s.filed

/-- The rule on the time for the claim: 30 days from delivery of the act to the party that files it, whatever the instruction said,
with the order to reject a late claim. Only condition: the claimant is the party to whom the act was delivered. -/
def claimLimit (src : Source) (day : Nat) : Norm Claim Treatment where
  source := src
  enacted := day
  scope s := s.byServedParty = true
  deontic := .duty fun s c => c = treatment s.actDelivered s.filed

/-- The witness: act delivered on day 0, wrongly said to be open to appeal; appeal lodged; the ruling rejecting it delivered on
day 40; claim filed on day 50, ten days later. -/
def misled : Claim :=
  { byServedParty := true, appealLies := false, toldAppealLies := true, appealed := true, missedBecauseOfAppeal := true
    alreadyInDispute := false, actDelivered := 0, rejectionDelivered := some 40, filed := 50 }

/-- A claim with a correct instruction, filed in time. -/
def ordinary : Claim :=
  { byServedParty := true, appealLies := false, toldAppealLies := false, appealed := false, missedBecauseOfAppeal := false
    alreadyInDispute := false, actDelivered := 0, rejectionDelivered := none, filed := 10 }

theorem collide (p u : Source) (d e : Nat) : Collide (wrongInstruction p d) (claimLimit u e) misled := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, by decide, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro c ⟨h, g⟩
  exact absurd ((h 40 rfl).symm.trans g) (by decide)

/-- Every case of the wrong instruction is a case of the general rule, and not the other way round. -/
theorem narrower (p u : Source) (d e : Nat) : MoreSpecific (wrongInstruction p d) (claimLimit u e) :=
  ⟨fun _ h => h.1, ordinary, rfl, fun h => absurd h.2.2.1 (by decide)⟩

/-- An earlier special rule against a later general one: the two rules of priority point opposite ways. -/
theorem genuine_of_later {p u : Source} {d e : Nat} (hord : p.jurisdiction = u.jurisdiction) (hrank : p.rank = u.rank)
    (hact : u.act ≠ p.act) (hd : 0 < d) (hlater : d < e) :
    GenuineConflict (wrongInstruction p d) (claimLimit u e) :=
  ⟨misled, collide p u d e,
    unsettled_specialis_posterior ⟨hord, hrank, narrower p u d e⟩ ⟨hord.symm, hrank.symm, hact, hd, hlater⟩⟩

/-- Control: the conflict rests on the dates. Were the law on administrative disputes not later, the special rule would
simply prevail and there would be no defect. -/
theorem settled_if_not_later {p u : Source} {d e : Nat} (hord : p.jurisdiction = u.jurisdiction) (hrank : p.rank = u.rank)
    (hstate : p.jurisdiction ≠ .state) (h : e ≤ d) : Settled (wrongInstruction p d) (claimLimit u e) := by
  refine ⟨⟨.specialis, rfl, hord, hrank, narrower p u d e⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (hp.2.2.1 ordinary rfl).2.2.1 (by decide)
  | posterior => exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hp.2.2.2.2 h)
  | express => exact hp.elim id fun h => h.1
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _, _⟩ | h
    · exact Rank.above_ne h hrank.symm
    · exact hstate (hord.trans h)
    · exact h

/-- Control: a claim that comes more than 30 days after the rejecting ruling too is late under both. -/
theorem no_collision_if_late_under_both (p u : Source) (d e : Nat) {s : Claim} {r : Nat}
    (hr : s.rejectionDelivered = some r) (h₁ : r + 30 < s.filed) (h₂ : s.actDelivered + 30 < s.filed) :
    ¬ Collide (wrongInstruction p d) (claimLimit u e) s := by
  intro hc
  refine hc.2.2 .rejectedAsLate ⟨fun q hq => ?_, ?_⟩
  · have : q = r := Option.some.inj (hq.symm.trans hr)
    subst this
    exact (if_neg (Nat.not_le.2 h₁)).symm
  · exact (if_neg (Nat.not_le.2 h₂)).symm

/-- The other reading, as a control: if the general rule is taken to leave the misled party to the procedure law (the wrong
instruction as an exception of it, though it has no such words), nothing collides. -/
theorem no_collision_if_exception (p u : Source) (d e : Nat) (s : Claim) :
    ¬ Collide (wrongInstruction p d)
      { claimLimit u e with exceptions := [{ source := p, holds := (wrongInstruction p d).scope }] } s :=
  fun hc => hc.2.1.2 _ (List.mem_singleton.2 rfl) hc.1.1

/-- Закон о општем управном поступку čl. 198 st. 7: "Кад против решења није могуће изјавити жалбу, а странка је погрешно
упућена да се против тог решења може жалити, па је изјавила жалбу и због тога пропустила рок за покретање управног спора овај
рок јој тече од дана достављања решења којим јој је жалба одбачена, ако странка није већ пре тога покренула управни спор."
Text of 13/02 (published 18 March 2002, in force on the eighth day, čl. 277); 87/07, 50/10 and 66/18 did not change it. -/
def procedure : Norm Claim Treatment :=
  wrongInstruction
    { jurisdiction := .rs
      rank := .law
      act := "Закон о општем управном поступку"
      gazette := "Službeni glasnik Republike Srpske 13/02, 87/07 (ispravka), 50/10, 66/18"
      article := "čl. 198 st. 7" }
    20020326

/-- Zakon o upravnim sporovima čl. 15 st. 2: "Tužba se podnosi u roku od 30 dana od dana dostavljanja upravnog akta stranci koja
podnosi tužbu." Čl. 22 st. 1 tač. 1: "Nadležni sud će u svakom stadijumu postupka rješenjem odbaciti tužbu ako utvrdi: … da je
tužba neblagovremena". The law has no exception for a wrong instruction and no clause that leaves the time to another law;
čl. 48 sends to the law on civil procedure only for what it does not regulate. St. 3 (public attorney) is another case.
109/05, published 8 December 2005, in force on the eighth day (čl. 69); 63/11 did not change these articles. -/
def disputes : Norm Claim Treatment :=
  claimLimit
    { jurisdiction := .rs
      rank := .law
      act := "Zakon o upravnim sporovima"
      gazette := "Službeni glasnik Republike Srpske 109/05, 63/11"
      article := "čl. 15 st. 2; čl. 22 st. 1 tač. 1" }
    20051216

/-- The party of `misled` files 50 days after the act and 10 days after the ruling that rejected its appeal. Under čl. 198 st. 7 the
claim is in time; under čl. 15 st. 2 it is late and the court must reject it. The procedure law's rule is the special one, the law
on administrative disputes the later one, and neither has a clause on the other. -/
theorem conflict : GenuineConflict procedure disputes :=
  genuine_of_later rfl rfl (by decide) (by decide) (by decide)

end BihLaw.Findings.Bih3519CrossCheck
