import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1759, cross-check (MH-1552)

Second formalization, written without reading `BihLaw.Findings.Bih1759` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1552 and the texts in
`corpus/canton-unsko-sanski/zakon-o-policijskim-sluzbenicima-unsko-sanskog-kantona/` and
`corpus/state/zakon-o-zastiti-tajnih-podataka/`.

**The cantonal text.**

* Čl. 2 st. 1, 2: the law applies to "policijske službenike zaposlene u Upravi policije Ministarstva unutrašnjih
  poslova Kantona" who are authorised to use police powers.
* Čl. 122 st. 1: "Radni odnos policijskog službenika prestaje u sljedećim slučajevima: … f) ukoliko je policijski
  službenik proglašen viškom u skladu sa članom 68.; … i) osobe kojima je konačnom odlukom nadležnog organa utvrđeno
  postojanje sigurnosne smetnje za pristup tajnim podacima u skladu sa Zakonom o zaštiti tajnih podataka;".
* Čl. 68 st. 1: "Višak policijskih službenika može se pojaviti isključivo u slučaju reorganizacije ili smanjenja obima
  posla policijskog organa." Surplus (tač. f) and the obstacle (tač. i) are thus two grounds, and only the first has the
  transfer to a vacant post (čl. 68 st. 3) and the severance pay (čl. 92 st. 1).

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
* Tač. i speaks of an obstacle "za pristup tajnim podacima": the basic check of police officers follows the procedure
  for the permit of the level POVJERLJIVO (ZZTP čl. 33 st. 4), so its final obstacle is one for such access.

**Priority.** Two legal orders, so *specialis*, *posterior* and an overriding clause do not order the norms. Neither
yields to the other. ZZTP čl. 87 st. 2 ("trenutno važeći propisi primjenjivat će se uporedo sa Zakonom, a u slučaju
različitih rješenja, primjenjivat će se odredbe ovoga zakona") says which law to apply, for the laws then in force
until they are harmonised; it is the higher order's claim to prevail, not a clause of the cantonal law giving way.
The cantonal law refers to the ZZTP ("u skladu sa Zakonom o zaštiti
tajnih podataka") for how the obstacle is found, not for what follows from it.
-/

namespace BihLaw.Findings.Bih1759CrossCheck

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
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o policijskim službenicima Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst", article }

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti tajnih podataka"
    gazette := "Službeni glasnik BiH 54/05, 12/09", article }

/-- Čl. 122 st. 1 tač. i: "Radni odnos policijskog službenika prestaje … osobe kojima je konačnom odlukom nadležnog
organa utvrđeno postojanje sigurnosne smetnje za pristup tajnim podacima u skladu sa Zakonom o zaštiti tajnih
podataka". Conditions: a police officer of čl. 2, an obstacle found by a final decision. Complies: the employment ends. -/
def cantonEnds : Norm Situation Conduct :=
  { source := cantonSrc "čl. 122 st. 1 tač. i"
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
is vacant. He or she falls under čl. 122 st. 1 tač. i (an officer, final obstacle), which ends the employment, and under
ZZTP čl. 32 st. 4 (subject to the check by čl. 33 st. 2 tač. a, final obstacle), which has the officer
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

/-- Control, on the reading not adopted: if tač. i ended only the police status, not the employment (its duty is then met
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

/-! ### Added after the comparison: the collective agreement

Neither module had modelled čl. 97 st. 2 of the cantonal law (inserted by 8/24): "Ukoliko je neko pravo iz radnog odnosa
drugačije uređeno ovim Zakonom, kolektivnim ugovorom ili Zakonom o radu primjenjuje se za policijskog službenika
najpovoljnije pravo." The police collective agreement (Službeni glasnik Unsko-sanskog kantona 13/24, for three years from
2. 4. 2024, čl. 73) makes the security obstacle a case of surplus (čl. 21 st. 1 tač. c). Whether how the employment ends is
'neko pravo iz radnog odnosa' is open (BIH-2415). The two theorems give the result of each reading. -/

/-- Tač. i with čl. 97 st. 2 read as an exception in the situations where a more favourable agreement `governs`. -/
def cantonEndsUnlessAgreement (governs : Situation → Prop) : Norm Situation Conduct :=
  { cantonEnds with exceptions := [⟨cantonSrc "čl. 97 st. 2", governs⟩] }

/-- Where the agreement governs the officer's case, tač. i does not, and nothing collides. -/
theorem not_genuine_if_agreement_governs (governs : Situation → Prop) (s : Situation) (h : governs s) :
    ¬ GenuineConflictAt (cantonEndsUnlessAgreement governs) stateReassigns s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, h⟩)

/-- Where it does not (no such agreement in force, or čl. 97 st. 2 does not reach the end of employment), the conflict stands. -/
theorem conflict_if_agreement_does_not_govern (governs : Situation → Prop) (h : ¬ governs witness) :
    GenuineConflict (cantonEndsUnlessAgreement governs) stateReassigns := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, ?_⟩, (collide_of_vacant_post witness rfl rfl rfl rfl).2⟩,
    unsettled_of_order_ne (by simp [cantonEndsUnlessAgreement, cantonEnds, stateReassigns, cantonSrc, stateSrc]) (fun h => h) (fun h => h)⟩
  intro e he
  rw [List.mem_singleton.1 he]
  exact h

end BihLaw.Findings.Bih1759CrossCheck
