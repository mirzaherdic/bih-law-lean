import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1760, cross-check (MH-1552)

Second formalization, written without reading `BihLaw.Findings.Bih1760` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1552 and the texts in
`corpus/canton-hercegovacko-neretvanski/zakon-o-policijskim-sluzbenicima-hercegovacko-neretvanskog-kantona/` and
`corpus/state/zakon-o-zastiti-tajnih-podataka/`.

**The cantonal text.**

* The text is 9/07 with its six amending laws applied by the project (`meta.json`); the last, 12/25, is in force from
  14. 8. 2025.
* Čl. 2 st. 1, 2: the law applies to "policijske službenike uposlene u Upravi policije Ministarstva unutarnjih poslova
  Županije" who are authorised to use police powers.
* Čl. 122 st. 1: "Radni odnos policijskog službenika prestaje u sljedećim slučajevima: … f) ukoliko je policijski
  službenik proglašen viškom sukladno člankom 68., … l) u slučaju da policijski službenik nije prošao sigurnosnu
  provjeru"; st. 4: "Policijski komesar donosi rješenje o prestanku radnog odnosa nakon konsultacija sa ministrom."
* Čl. 53a: candidates "upućuju se na liječnički pregled i sigurnosnu provjeru sukladno Zakonu o zaštiti tajnih
  podataka": the 'sigurnosna provjera' of this law is that of the ZZTP.
* Čl. 68 st. 1: "Višak policijskih službenika se može pojaviti isključivo u slučaju preustroja ili smanjenja opsega
  rada policijskog organa." Surplus (tač. f) and the failed check (tač. l) are thus two grounds, and only the first has
  the transfer to a vacant post (čl. 68 st. 3) and the severance pay (čl. 92 st. 1).

**The state text** (Zakon o zaštiti tajnih podataka, ZZTP).

* Čl. 2: the law binds "organi uprave na svim drugim nivoima vlasti … kao i zaposlenici u tim organima". Čl. 33
  st. 2 tač. a: the basic security check of "policijske službenike" is made by SIPA, "Izuzetno od odredbi čl. 30. i
  31."; st. 3 tač. c counts "upravne institucije nadležne za obavljanje policijskih poslova u BiH" as security
  organs. The exception changes who makes the check; nothing in čl. 33 takes police officers out of čl. 32.
* Čl. 32 st. 2: persons "kojima je konačnom odlukom nadležnog organa utvrđena sigurnosna smetnja ili koje su
  podnijele pismeni zahtjev za obustavu sigurnosne provjere ne mogu dalje obavljati dužnost, odnosno posao za koji je
  obavljena ili obustavljena sigurnosna provjera."
* Čl. 32 st. 3: to them "primjenjivat će se odredbe o prekobrojnosti u zakonima koji reguliraju ovu oblast. Izuzetno
  od odredbi tih posebnih zakona, prekobrojnost u ovom slučaju nastupa kada je i kod osobe konačnom odlukom …
  utvrđeno postojanje sigurnosne smetnje."
* Čl. 32 st. 4: they "proglašavaju se prekobrojnim, odnosno stavljaju na raspolaganje kada odluka … postane konačna.
  … Iste osobe raspoređuju se isključivo na upražnjena radna mjesta u istoj ili drugoj instituciji, u skladu sa
  Zakonom. U slučaju nemogućnosti raspoređivanja zbog nepostojanja sličnih radnih mjesta, tim osobama prestaje radni
  odnos, uz otpremninu utvrđenu Zakonom." Čl. 61 st. 1 says the same of a person whose permit is withdrawn; that is
  another trigger and is not modelled.

**The norms.** Both speak to the employer's side: what becomes of the officer's employment after the final decision.

* *Canton*: the employment ends, on this ground alone.
* *State*: the officer is declared surplus; while a similar post is vacant he or she is assigned to it, and the
  employment does not end; it ends, with severance pay, only when there is none.

**The witness.** A serving police officer of the canton is found, by a decision that has become final, to have a
security obstacle; a similar post for which no security check is required is vacant. The canton's law ends the
employment; the state law keeps it and moves the officer to that post.

**Readings.**

* "Radni odnos policijskog službenika prestaje" is read as the end of the employment, not only of the police status:
  čl. 122 st. 2 makes the loss of the status a consequence of the end of employment ("Po prestanku radnog odnosa
  gubi se status policijskog službenika"). `honoured_together_if_status_only` shows what the other reading gives.
* The conflict lies in the cases with a similar vacant post. Without one, the cantonal law ends the employment and is
  silent on the declaration and the severance pay (čl. 92 st. 1 gives it for redundancy only, but forbids nothing), so
  both laws can be honoured: `honoured_together_without_post`.
* Čl. 68 st. 1 of the cantonal law ("isključivo") would not allow the declaration of surplus in this case; čl. 32
  st. 3 of the state law answers it ("Izuzetno od odredbi tih posebnih zakona"). The conflict does not rest on it.
* 'Slična radna mjesta' has unclear borders. The situation type takes only the clear cases: a vacant post equal
  to the officer's in qualifications and pay, which is similar on any reading, or no vacant post at all.
* "Nije prošao sigurnosnu provjeru" is read narrowly: an obstacle found by a final decision. Whether it also covers a
  decision still open to appeal, or a check stopped at the officer's request, is left open; the witness needs neither.
* Tač. l speaks of a "policijski službenik", so of a person already employed, not only of a candidate (čl. 53a).

**Priority.** Two legal orders, so *specialis*, *posterior* and an overriding clause do not order the norms. Neither
yields to the other. ZZTP čl. 87 st. 2 ("trenutno važeći propisi primjenjivat će se uporedo sa Zakonom, a u slučaju
različitih rješenja, primjenjivat će se odredbe ovoga zakona") says which law to apply, for the laws then in force
until they are harmonised; it is the higher order's claim to prevail, not a clause of the cantonal law giving way.
The cantonal law refers to the ZZTP (čl. 53a) for how the check is made,
not for what follows from it.
-/

namespace BihLaw.Findings.Bih1760CrossCheck

open BihLaw

/-- How the officer's basic security check stands. -/
inductive CheckOutcome where
  /-- not made, or under way -/
  | pending
  /-- no security obstacle -/
  | passed
  /-- an obstacle is found, but the decision is not final (ZZTP čl. 31 st. 2: an appeal is open) -/
  | obstacleNotFinal
  /-- an obstacle is found by a final decision (ZZTP čl. 32 st. 2) -/
  | obstacleFinal
  /-- stopped at the person's own written request (ZZTP čl. 30 st. 6 tač. a, čl. 32 st. 2) -/
  | stoppedAtOwnRequest
  deriving DecidableEq, Repr

/-- A person working in a public body in Bosnia and Herzegovina to which the ZZTP applies (čl. 2). -/
structure Situation where
  /-- a police officer with police powers employed in the canton's Uprava policije (čl. 2 st. 1, 2) -/
  cantonalPoliceOfficer : Bool
  /-- the person's work requires the basic security check (ZZTP čl. 30 st. 1; čl. 33 st. 2 tač. a, b) -/
  subjectToCheck : Bool
  check : CheckOutcome
  /-- a post that needs no security check, equal to the person's own in qualifications and pay, is vacant in the same
  or another institution; false: no post is vacant to which the person could be assigned -/
  similarPostVacant : Bool
  deriving DecidableEq, Repr

/-- What the employer does about the employment after the check. -/
structure Conduct where
  /-- declares the person surplus / puts at disposal -/
  declaresSurplus : Bool
  /-- assigns the person to the vacant post -/
  assignsToVacantPost : Bool
  /-- the employment ends -/
  employmentEnds : Bool
  /-- pays severance -/
  paysSeverance : Bool
  deriving DecidableEq, Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o policijskim službenicima Hercegovačko-neretvanske županije"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 9/07, 9/12, 7/19, 5/22, 12/22, 5/23, 12/25", article }

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti tajnih podataka"
    gazette := "Službeni glasnik BiH 54/05, 12/09", article }

/-- Čl. 122 st. 1 tač. l: "Radni odnos policijskog službenika prestaje … u slučaju da policijski službenik nije prošao
sigurnosnu provjeru". Conditions: a police officer of čl. 2, who has not passed the check; read narrowly as a
final finding of an obstacle. Complies: the employment ends. -/
def cantonEnds : Norm Situation Conduct :=
  { source := cantonSrc "čl. 122 st. 1 tač. l"
    scope := fun s => s.cantonalPoliceOfficer = true ∧ s.check = .obstacleFinal
    deontic := .duty fun _ c => c.employmentEnds = true }

/-- ZZTP čl. 32 st. 4 with st. 2 and 3. Conditions: a person subject to the check (čl. 30 st. 1, čl. 33 st. 2) with an
obstacle found "konačnom odlukom", or who asked in writing for the check to stop. Complies: a declaration of surplus;
then, if a similar post is vacant, assignment to it with the employment going on ("raspoređuju se isključivo na
upražnjena radna mjesta"); if none is, the end of the employment with severance pay. -/
def stateReassigns : Norm Situation Conduct :=
  { source := stateSrc "čl. 32 st. 4"
    scope := fun s => s.subjectToCheck = true ∧
      (s.check = .obstacleFinal ∨ s.check = .stoppedAtOwnRequest)
    deontic := .duty fun s c => c.declaresSurplus = true ∧
      (s.similarPostVacant = true → c.assignsToVacantPost = true ∧ c.employmentEnds = false) ∧
      (s.similarPostVacant = false → c.employmentEnds = true ∧ c.paysSeverance = true) }

/-- A serving officer with a final obstacle; a similar post is vacant. -/
def witness : Situation :=
  { cantonalPoliceOfficer := true, subjectToCheck := true, check := .obstacleFinal, similarPostVacant := true }

theorem unsettled : ¬ Settled cantonEnds stateReassigns ∧ ¬ Settled stateReassigns cantonEnds :=
  unsettled_of_order_ne (by simp [cantonEnds, stateReassigns, cantonSrc, stateSrc]) (fun h => h) (fun h => h)

/-- The norms collide for every cantonal officer with a final obstacle for whom a similar post is vacant. -/
theorem collide_of_vacant_post (s : Situation) (ho : s.cantonalPoliceOfficer = true)
    (hc : s.subjectToCheck = true) (hf : s.check = .obstacleFinal) (hv : s.similarPostVacant = true) :
    Collide cantonEnds stateReassigns s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨ho, hf⟩, Norm.applies_of_no_exceptions rfl ⟨hc, Or.inl hf⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have h3 : c.employmentEnds = false := (h2.2.1 hv).2
  have h4 : c.employmentEnds = true := h1
  rw [h3] at h4
  cases h4

/-- **Conflict.** A police officer of the canton has a security obstacle found by a final decision, and a similar post
is vacant. He or she falls under čl. 122 st. 1 tač. l (an officer, the check not passed), which ends the employment,
and under ZZTP čl. 32 st. 4 (subject to the check by čl. 33 st. 2 tač. a, final obstacle), which has the officer
declared surplus and assigned to the vacant post, the employment going on. No conduct does both. -/
theorem conflict : GenuineConflict cantonEnds stateReassigns :=
  ⟨witness, collide_of_vacant_post witness rfl rfl rfl rfl, unsettled⟩

/-- Control: where no post is vacant, one conduct honours both: declare surplus, end the employment, pay severance.
The cantonal law's silence on severance is no prohibition. -/
theorem honoured_together_without_post (s : Situation) (hv : s.similarPostVacant = false) :
    ¬ Collide cantonEnds stateReassigns s := by
  intro ⟨_, _, h⟩
  refine h ⟨true, false, true, true⟩ ⟨rfl, rfl, ?_, fun _ => ⟨rfl, rfl⟩⟩
  intro h'
  rw [hv] at h'
  cases h'

/-- Control, on the reading not adopted: if tač. l ended only the police status, not the employment (its duty is then met
by taking the officer off police work, which the assignment does), the state law's conduct would meet it. -/
def cantonEndsStatusOnly : Norm Situation Conduct :=
  { cantonEnds with deontic := .duty fun _ c => c.employmentEnds = true ∨ c.assignsToVacantPost = true }

theorem honoured_together_if_status_only (s : Situation) :
    ¬ Collide cantonEndsStatusOnly stateReassigns s := by
  intro hc
  cases hv : s.similarPostVacant with
  | false =>
    exact hc.2.2 ⟨true, false, true, true⟩
      ⟨Or.inl rfl, rfl, fun h => (by rw [hv] at h; cases h), fun _ => ⟨rfl, rfl⟩⟩
  | true =>
    exact hc.2.2 ⟨true, true, false, false⟩
      ⟨Or.inr rfl, rfl, fun _ => ⟨rfl, rfl⟩, fun h => (by rw [hv] at h; cases h)⟩

end BihLaw.Findings.Bih1760CrossCheck
