import BihLaw.Defeasible

/-!
# BIH-2408, cross-check (MH-2208)

Second formalization, written from the articles before the first one was opened.

* Zakon o koncesijama Bosne i Hercegovine, čl. 33 st. 1: the Concessions Commission itself fines responsible persons and
  officers of the concessionaire 1.000 KM to 10.000 KM for false statements; čl. 16 tač. e: conducting the proceedings for the
  misdemeanours of čl. 33 is in its exclusive competence.
* Zakon o prekršajima (state), čl. 26 st. 1, čl. 27 st. 2: an authorised body acts by an order, only for a fixed, calculated or
  lowest fine, or asks the court.

Amounts are in KM.
-/

namespace BihLaw.Findings.Bih2408CrossCheck

/-- The act that lays the misdemeanour down. -/
inductive Law where
  | concessions
  | otherStateLaw
  | otherLegalOrder
  deriving DecidableEq

inductive Body where
  | concessionsCommission
  | otherAuthorised
  | court
  | other
  deriving DecidableEq

/-- How the fine is laid down. -/
inductive Fine where
  | fixed (amount : Nat)
  | formula (amount : Nat)
  | range (lowest highest : Nat)
  deriving DecidableEq

/-- A misdemeanour a body deals with. -/
structure Case where
  law : Law
  body : Body
  fine : Fine
  /-- The offender is a responsible person or officer of the concessionaire. -/
  concessionairesOfficer : Bool
  /-- A false statement made to secure the transfer of a stake or shares, or on which the Commission approved it. -/
  falseStatement : Bool
  /-- The concession was granted after the concessions law entered into force (its čl. 32 st. 1). -/
  concessionUnderLaw : Bool
  /-- Months since the act; the right to start proceedings lapses after a year (čl. 33 st. 6). -/
  months : Nat

/-- The fine the body itself imposes, without a court; none when it asks the court or does nothing. -/
structure Conduct where
  imposed : Option Nat

/-- Zakon o prekršajima čl. 3 st. 1 tač. a: police, inspectors, and '3) ministarstvo, preduzeće ili drugo pravno lice koje ima
javna ovlaštenja i u čiju nadležnost spada direktno ili indirektno provođenje bilo kojeg zakona ili propisa koji propisuje
prekršaje'. The Commission is a 'nezavisno regulatorno tijelo' (Zakon o koncesijama čl. 5 st. 1) that carries out that law and
its čl. 33. The act does not say it is a legal person, so that it is an authorised body is an inference. -/
def Body.authorised : Body → Prop
  | .concessionsCommission => True
  | .otherAuthorised => True
  | _ => False

/-- The only fines an order may impose (čl. 27 st. 2). -/
def Fine.byOrder : Fine → Nat → Prop
  | .fixed a, x => x = a
  | .formula a, x => x = a
  | .range lo _, x => x = lo

def concessionsSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o koncesijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 32/02, 56/04", article := "čl. 33 st. 1; čl. 16 tač. e" }

def misdemeanourSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article := article }

/-- Čl. 33 st. 1: 'Komisija će kazniti novčanom kaznom u iznosu od 1.000 KM do 10.000 KM odgovorna lica i službenike koncesionara
koji daju lažne izjave radi obezbjeđenja transfera udjela, dionica ili uvjerenja o dionicama ili na osnovu kojih Komisija izda
odobrenje za transfer (član 30. stav 1.).' Čl. 16: 'U isključivoj nadležnosti Komisije je: … e) vođenje postupka u slučaju
prekršaja iz člana 33.' Within the range the Commission chooses. -/
def commissionFines : Norm Case Conduct :=
  { source := concessionsSource
    enacted := 20021115
    scope := fun s => s.law = .concessions ∧ s.body = .concessionsCommission ∧ s.fine = .range 1000 10000 ∧
      s.concessionairesOfficer = true ∧ s.falseStatement = true ∧ s.concessionUnderLaw = true ∧ s.months < 12
    deontic := .permission fun _ c => ∃ x, c.imposed = some x ∧ 1000 ≤ x ∧ x ≤ 10000 }

/-- Čl. 26 st. 1: 'Prekršajni postupak može pokrenuti ovlašteni organ na sljedeći način: a) izdavanjem prekršajnog naloga; ili b)
podnošenjem zahtjeva za pokretanje prekršajnog postupka nadležnom sudu.' Čl. 27 st. 2: 'Prekršajni nalog se može izdati samo u
slučajevima kada odgovarajući zakon ili drugi propis određuje fiksnu novčanu kaznu, kada novčana kazna može biti izračunata
korištenjem matematičke formule, ili kada ovlašteni organ odluči da izrekne minimalnu novčanu kaznu'. Any other fine is for the
court (čl. 34). It binds every authorised body for every misdemeanour of state law (čl. 1). One misdemeanour is modelled; for
several, čl. 27 st. 3 allows a joint fine. -/
def onlyByOrder : Norm Case Conduct :=
  { source := misdemeanourSource "čl. 26 st. 1; čl. 27 st. 2"
    enacted := 20070612
    scope := fun s => s.law ≠ .otherLegalOrder ∧ s.body.authorised
    deontic := .duty fun s c => ∀ x, c.imposed = some x → s.fine.byOrder x }

/-- A director of a concessionaire made a false statement three months ago to have a transfer of shares approved. -/
def witness : Case :=
  { law := .concessions, body := .concessionsCommission, fine := .range 1000 10000, concessionairesOfficer := true
    falseStatement := true, concessionUnderLaw := true, months := 3 }

theorem special_narrower : MoreSpecific commissionFines onlyByOrder := by
  constructor
  · intro t ⟨hl, hb, _⟩
    exact ⟨by simp [hl], by simp [hb, Body.authorised]⟩
  · exact ⟨{ witness with law := .otherStateLaw }, ⟨by simp, trivial⟩, by simp [commissionFines]⟩

/-- The concessions law is earlier and special, the misdemeanour law later and general; neither has a clause on the other. -/
theorem unsettled : ¬ Settled commissionFines onlyByOrder ∧ ¬ Settled onlyByOrder commissionFines :=
  unsettled_specialis_posterior ⟨rfl, rfl, special_narrower⟩
    ⟨rfl, rfl, by simp [onlyByOrder, commissionFines, misdemeanourSource, concessionsSource], by decide, by decide⟩

/-- The concessions law lets the Commission fine the director 5.000 KM itself; the misdemeanour law lets an authorised body
impose only the lowest fine of a range, here 1.000 KM, and leaves any other to the court. -/
theorem conflict : GenuineConflict commissionFines onlyByOrder := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨by decide, trivial⟩, ⟨some 5000⟩, ⟨5000, rfl, by decide, by decide⟩, ?_⟩, unsettled⟩
  intro h
  exact absurd (h 5000 rfl) (by simp [Fine.byOrder, witness])

/-! ## Controls -/

/-- The lowest fine is lawful under both laws. -/
theorem lowest_fine_meets_both : ∃ c : Conduct, (∃ x, c.imposed = some x ∧ 1000 ≤ x ∧ x ≤ 10000) ∧
    ∀ x, c.imposed = some x → witness.fine.byOrder x :=
  ⟨⟨some 1000⟩, ⟨1000, rfl, by decide, by decide⟩, fun x h => by
    simp at h; simp [Fine.byOrder, witness, h]⟩

/-- The reading not taken: the Commission, not said to be a legal person, is no authorised body, and čl. 27 does not reach it. This says
nothing about čl. 9, which leaves misdemeanours to the courts and would then collide more widely (`conflict_if_not_authorised` in the
first module, seen in the comparison). -/
def onlyByOrderWithoutCommission : Norm Case Conduct :=
  { onlyByOrder with scope := fun s => onlyByOrder.scope s ∧ s.body ≠ .concessionsCommission }

theorem no_conflict_if_not_authorised : ¬ GenuineConflict commissionFines onlyByOrderWithoutCommission := by
  intro ⟨_, ⟨ha, hb, _⟩, _⟩
  exact hb.1.2 ha.1.2.1

/-- The other reading not taken: 'Komisija će kazniti' only names the body that has the offender punished, within the ways the
misdemeanour law gives it. -/
def commissionFinesWithinOrders : Norm Case Conduct :=
  { commissionFines with
    deontic := .permission fun s c => ∃ x, c.imposed = some x ∧ 1000 ≤ x ∧ x ≤ 10000 ∧ s.fine.byOrder x }

theorem no_conflict_if_within_orders : ¬ GenuineConflict commissionFinesWithinOrders onlyByOrder := by
  intro ⟨_, ⟨_, _, _, ⟨x, hx, _, _, ho⟩, hn⟩, _⟩
  exact hn fun y hy => by
    rw [hx] at hy
    cases hy
    exact ho

end BihLaw.Findings.Bih2408CrossCheck
