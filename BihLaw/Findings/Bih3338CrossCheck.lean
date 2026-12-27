import BihLaw.Defeasible

/-!
# BIH-3338, blind cross-check (MH-2495)

Written from the claim and the corpus text, before the first formalization was opened.

* Zakon o javnom okupljanju (Hercegovačko-neretvanski kanton, 4/00, 13/08) čl. 18: 'Novčanom kaznom od 20 KM do 100 KM kaznit će se za prekršaj: 1. Redar koji za vrijeme
  održavanja javnog okupljanja nosi oružje ili uniformu …, 2. Lice koje je isključeno s javnog okupljanja a ne napusti mjesto javnog okupljanja …, 3. Ko na javnom okupljanju ili
  na putu prema mjestu održavanja … nosi oružje ili predmete namijenjene ili podobne za nanošenje ozljeda ili oštećivanje imovine …, 4. Ko na javnom okupljanju nosi oznake ili
  druge simbole, čime se podstiče nasilje, nacionalna ili vjerska mržnja …'. 13/08 changed čl. 7, 17 and 20 to 22 only, so the amounts are those of 4/00.
* FBiH Zakon o prekršajima (63/14, 19/25) čl. 22 st. 4: 'Novčana kazna za fizičko lice ne može se propisati u iznosu nižem od 30,00 KM, za odgovornu osobu u pravnom licu u iznosu
  nižem od 50,00 KM, za pravno lice u iznosu nižem od 500,00 KM, a za osobu koja obavlja samostalnu poslovnu djelatnost - obrt u iznosu nižem od 100,00 KM.'
* Čl. 12 st. 1 names the laws of a canton among those that lay down misdemeanours; st. 2: 'Organi ovlašteni za donošenje propisa o prekršajima mogu propisivati samo kazne i
  zaštitne mjere predviđene ovim zakonom i u granicama koje određuje ovaj zakon.'
* Čl. 19: a fine may be mitigated below the least one laid down for the misdemeanour, 'ali ne ispod najmanje zakonske mjere te vrste kazne'. So 30 KM holds with
  mitigating circumstances too.
* Čl. 54 st. 2: a misdemeanour order may be issued where the authority 'odluči izreći minimalnu novčanu kaznu'. For čl. 18 that is 20 KM and nothing else.
* Čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.' St. 4 gave six months to align the fines; they
  ended in February 2015.

Reading: čl. 22 st. 4 is worded for the lawmaker ('ne može se propisati'). It also binds whoever imposes the fine: čl. 113 st. 2 tells them to apply this law, and
čl. 19 holds even a mitigated fine to the least amount. An inference; `no_collision_if_lawmaker_only` is the other reading.

Priority: two legal orders, so no rule settles the pair; čl. 113 st. 2 names the norm to apply (the federal one).

Not modelled: immunity (čl. 9), minors (Dio prvi, III), a suspended fine or a reprimand (čl. 25, 27) and half payment (čl. 23 st. 2). The witness is an adult without
immunity who is fined; half payment changes what is paid, not the fine imposed.
-/

namespace BihLaw.Findings.Bih3338CrossCheck

open BihLaw

/-- The offender, by the classes of čl. 22 st. 4. -/
inductive Offender where
  | naturalPerson
  | responsiblePerson
  | legalPerson
  /-- a person who carries on an independent business (obrt), fined for it -/
  | trader
  deriving DecidableEq

/-- The misdemeanour. -/
inductive Breach where
  /-- cantonal law čl. 18 item 1 -/
  | stewardArmedOrInUniform
  /-- item 2 -/
  | excludedPersonStays
  /-- item 3 -/
  | carriesWeaponOrHarmfulObject
  /-- item 4 -/
  | wearsSymbolsInciting
  /-- any other misdemeanour of a regulation named in čl. 12 st. 1 -/
  | other
  deriving DecidableEq

/-- Who acts on the fine. -/
inductive Step where
  /-- a lawmaker lays it down -/
  | layingDown
  /-- a court imposes it (čl. 16 st. 1) -/
  | byCourt
  /-- an authorised body imposes it by a misdemeanour order (čl. 16 st. 2, 54) -/
  | byOrder
  deriving DecidableEq

structure Case where
  step : Step
  offender : Offender
  breach : Breach
  /-- at a public gathering in the canton (for item 3 also on the way to it) -/
  atGatheringInCanton : Bool
  /-- day of the breach and of all that follows, `YYYYMMDD` -/
  day : Nat

/-- The fine, in fening. -/
abbrev Fine := Nat

/-- The least fine of čl. 22 st. 4, in fening. -/
def least : Offender → Nat
  | .naturalPerson => 3000
  | .responsiblePerson => 5000
  | .legalPerson => 50000
  | .trader => 10000

/-- What čl. 18 allows to be imposed: a court any fine from 20 to 100 KM, an order only the least one (čl. 54 st. 2). -/
def cantonalFine (s : Case) (c : Fine) : Prop :=
  match s.step with
  | .byOrder => c = 2000
  | _ => 2000 ≤ c ∧ c ≤ 10000

/-- When čl. 18 governs: one of its four breaches at a gathering in the canton, by a person ('Redar', 'Lice', 'Ko'; legal persons and those responsible in them stand in
čl. 17 only), while the law is in force (1. 8. 2000), and a fine is imposed. -/
def CantonalScope (s : Case) : Prop :=
  s.step ≠ .layingDown ∧ s.breach ≠ .other ∧ s.atGatheringInCanton = true ∧
    (s.offender = .naturalPerson ∨ s.offender = .trader) ∧ 20000801 ≤ s.day

def cantonalSource : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o javnom okupljanju"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/00, 13/08", article := "čl. 18 st. 1" }

/-- Cantonal law čl. 18 st. 1: 'Novčanom kaznom od 20 KM do 100 KM kaznit će se za prekršaj: …', the power to impose any fine of the range. -/
def fineFromTwenty : Norm Case Fine :=
  { source := cantonalSource
    enacted := 20000801
    scope := CantonalScope
    deontic := .permission cantonalFine }

/-- FBiH law čl. 22 st. 4 with čl. 12 st. 2, 19 and 113 st. 2: no fine below the least amount for the offender's class, for a misdemeanour of any regulation of čl. 12 st. 1,
mitigated or not. In force since 14. 8. 2014. -/
def noFineBelowLeast : Norm Case Fine :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima"
                gazette := "Službene novine Federacije BiH 63/14, 19/25"
                article := "čl. 22 st. 4; čl. 12 st. 2; čl. 19; čl. 113 st. 2" }
    enacted := 20140814
    scope := fun s => 20140814 ≤ s.day
    overrides := fun src => src.rank = .law
    deontic := .duty fun s c => least s.offender ≤ c }

/-- An adult participant wears a symbol that incites hatred at a protest in Mostar on 1. 6. 2026 and is fined by the court. -/
def witness : Case :=
  { step := .byCourt, offender := .naturalPerson, breach := .wearsSymbolsInciting
    atGatheringInCanton := true, day := 20260601 }

theorem witness_cantonal : fineFromTwenty.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl, Or.inl rfl, by decide⟩

theorem witness_federal : noFineBelowLeast.applies witness :=
  Norm.applies_of_no_exceptions rfl (show 20140814 ≤ 20260601 by decide)

theorem unsettled : ¬ Settled fineFromTwenty noFineBelowLeast ∧ ¬ Settled noFineBelowLeast fineFromTwenty :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Witness: a participant who wears a symbol inciting hatred at a protest in the canton is fined 20 KM by the court. Čl. 18 st. 1 item 4 of the cantonal law allows that
fine; the offender is a natural person, and the federal law allows no fine under 30 KM for one. -/
theorem conflict : GenuineConflict fineFromTwenty noFineBelowLeast := by
  refine ⟨witness, ⟨witness_cantonal, witness_federal, 2000, ?_, ?_⟩, unsettled⟩
  · exact (show 2000 ≤ 2000 ∧ 2000 ≤ 10000 by decide)
  · exact (show ¬ 3000 ≤ 2000 by decide)

/-- Čl. 18 as the duty to impose a fine of its range. -/
def fineFromTwentyDuty : Norm Case Fine :=
  { fineFromTwenty with deontic := .duty cantonalFine }

/-- The same breach, dealt with by a misdemeanour order. -/
def orderWitness : Case := { witness with step := .byOrder }

/-- With a misdemeanour order no fine honours both: the order may impose only the least fine of čl. 18, 20 KM. -/
theorem duty_conflict_for_order : GenuineConflict fineFromTwentyDuty noFineBelowLeast := by
  refine ⟨orderWitness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl, Or.inl rfl, by decide⟩
  · exact Norm.applies_of_no_exceptions rfl (show 20140814 ≤ 20260601 by decide)
  · intro c ⟨h, h'⟩
    have h : c = 2000 := h
    have h' : 3000 ≤ c := h'
    exact absurd (h ▸ h') (by decide)

/-- A court can stay within both laws with a fine from 30 to 100 KM: before it the clash is about the lowest part of the range. -/
theorem court_can_honour_both : cantonalFine witness 3000 ∧ least witness.offender ≤ 3000 :=
  ⟨(show 2000 ≤ 3000 ∧ 3000 ≤ 10000 by decide), (show 3000 ≤ 3000 by decide)⟩

/-- Čl. 22 st. 4 read as speaking to lawmakers only. -/
def lawmakerOnly : Norm Case Fine :=
  { noFineBelowLeast with scope := fun s => s.step = .layingDown ∧ 20140814 ≤ s.day }

/-- Control, reading not taken: then nothing collides when a fine is imposed. -/
theorem no_collision_if_lawmaker_only (s : Case) : ¬ Collide fineFromTwenty lawmakerOnly s :=
  fun ⟨ha, hb, _⟩ => ha.1.1 hb.1.1

/-- Control: before the federal law was in force, nothing collides. -/
theorem no_collision_before (s : Case) (h : s.day < 20140814) : ¬ Collide fineFromTwenty noFineBelowLeast s := by
  intro ⟨_, hb, _⟩
  have hb : 20140814 ≤ s.day := hb.1
  omega

end BihLaw.Findings.Bih3338CrossCheck
