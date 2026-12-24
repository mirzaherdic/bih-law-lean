import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1760: police officer of Hercegovačko-neretvanski kanton who has not passed the security check: the employment ends (Zakon o policijskim službenicima čl. 122 st. 1 tač. l) vs the officer is surplus and is placed on a vacant post (state Zakon o zaštiti tajnih podataka čl. 32 st. 4, 61 st. 1)

Formalized in MH-1276, on the same reading as BIH-1425 (civil servants of Unsko-sanski kanton).

HNK Zakon o policijskim službenicima:
* čl. 122 st. 1: 'Radni odnos policijskog službenika prestaje u sljedećim slučajevima: … f) ukoliko je policijski službenik proglašen viškom sukladno
  člankom 68., … l) u slučaju da policijski službenik nije prošao sigurnosnu provjeru' (tač. l added by 12/25). St. 4: the police commissioner issues
  the decision.
* čl. 53a: 'Kandidati iz članka 53. stavak (4) upućuju se na liječnički pregled i sigurnosnu provjeru sukladno Zakonu o zaštiti tajnih podataka.'
* čl. 68 st. 1: 'Višak policijskih službenika se može pojaviti isključivo u slučaju preustroja ili smanjenja opsega rada policijskog organa.'
* čl. 92 st. 1: severance 'U slučaju otpusta zbog viška policijskih službenika'.

State Zakon o zaštiti tajnih podataka (ZZTP):
* čl. 2: the law binds 'organi uprave na svim drugim nivoima vlasti' that produce, have access to and use such data.
* čl. 32 st. 2: 'Osobe kojima je konačnom odlukom nadležnog organa utvrđena sigurnosna smetnja … ne mogu dalje obavljati dužnost, odnosno posao
  za koji je obavljena ili obustavljena sigurnosna provjera.'
* čl. 32 st. 3: 'Na osobe iz stava (2) ovog člana primjenjivat će se odredbe o prekobrojnosti u zakonima koji reguliraju ovu oblast. Izuzetno od
  odredbi tih posebnih zakona, prekobrojnost u ovom slučaju nastupa kada je i kod osobe konačnom odlukom nadležnog organa utvrđeno postojanje
  sigurnosne smetnje.'
* čl. 32 st. 4: 'Osobe na koje se odnosi stav (2) ovog člana proglašavaju se prekobrojnim, odnosno stavljaju na raspolaganje kada odluka, u skladu s
  članom 31. ovog zakona, postane konačna. … Iste osobe raspoređuju se isključivo na upražnjena radna mjesta u istoj ili drugoj instituciji, u
  skladu sa Zakonom. U slučaju nemogućnosti raspoređivanja zbog nepostojanja sličnih radnih mjesta, tim osobama prestaje radni odnos, uz
  otpremninu utvrđenu Zakonom.' Čl. 61 st. 1 says the same of a person whose clearance is withdrawn.
* čl. 33 st. 2: 'Izuzetno od odredbi čl. 30. i 31. ovog zakona, osnovnu sigurnosnu provjeru obavljat će Državna agencija za istrage i zaštitu (SIPA)
  za sljedeća lica: a) policijske službenike'. It changes who carries out the check and leaves čl. 32 on its consequences untouched.

The questions of the issue.
* Čl. 32 st. 3 and čl. 87 st. 2 ZZTP do not settle the pair. Čl. 32 st. 3 sets aside the special laws' provisions 'o prekobrojnosti' on when a surplus
  arises (cantonal čl. 68 st. 1); a separate ground on which the employment ends is no such provision. Čl. 87 st. 2 gives precedence over 'trenutno
  važeći propisi', the regulations in force in 2005; the cantonal law is later. If either did reach the ground, it would name the norm to apply
  but not settle a pair of two legal orders (`docs/method/conflicts.md`, on čl. 113 of the misdemeanour law): `conflict_if_state_clause_reaches`.
* Which check tač. l means. The law names one 'sigurnosna provjera', that of ZZTP (čl. 53a); the check of worthiness of čl. 47 is made by a police
  station and has another name. Čl. 53a sends only candidates to it, but tač. l speaks of a 'policijski službenik' whose 'radni odnos' ends, which a
  candidate has not; it has no words that confine it to the check on admission. If it did mean only that check, it would still end the employment of an
  officer already at work, whom čl. 32 st. 2 and 4 govern like all persons who 'ne mogu dalje obavljati' the work (`conflict_if_admission_only`).
* When the check is 'not passed'. Tač. l does not ask that the result be final. The collision needs no answer: the witness has a final decision that
  there is an obstacle, and then the check is not passed on any reading.
* The ground is not the last step of the state procedure. It stands beside tač. f (surplus under čl. 68), which already covers that step, and čl. 68
  st. 1 keeps a surplus 'isključivo' for reorganisation or less work. The laws of Kanton Sarajevo (čl. 118 st. 1 m) and Srednjobosanski kanton
  (čl. 122 st. 1 m) add 'a nakon što rješenje o prekobrojnosti postane konačno'; this one does not.
* A vacant post in the police body. Čl. 32 st. 2 bars the work 'za koji je obavljena' the check, not every post, and st. 4 places the person 'u istoj ili
  drugoj instituciji'. The head lists the posts that are subject to a check (čl. 35 st. 2), and the kind of check follows the degree of the data
  (čl. 38). So a post in the same body that the obstacle does not bar is a case the state law itself has in view. If čl. 33 st. 4 were read as making
  every post in a police body unfit for such a person, only posts elsewhere would remain, and there nothing collides
  (`no_collision_if_post_elsewhere`).

Modelling choices.
* Conduct: what becomes of the person. Read most mildly, a move to another institution ends the officer's employment in this body, so it meets the
  cantonal law; the witness has a vacant post in the same body only.
* Severance is no second clash: the cantonal čl. 92 grants it for a surplus and does not deny it here, unlike čl. 54 of the civil service law
  (BIH-1425) (`no_collision_if_no_post`).
* A person who refuses the placement is not modelled; the state law says nothing of it.
* Priority: two legal orders and no yielding clause (`unsettled_of_order_ne`). Whether the state may regulate employment in cantonal bodies is a
  question of competence and is not decided here.
-/

namespace BihLaw.Findings.Bih1760

open BihLaw

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o policijskim službenicima Hercegovačko-neretvanske županije",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 9/07, 9/12, 7/19, 5/22, 12/22, 5/23, 12/25", article }

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti tajnih podataka",
    gazette := "Službeni glasnik BiH 54/05, 12/09", article }

/-- A person after a security check. -/
structure Case where
  /-- A police officer employed in the canton's police body (cantonal law čl. 2 st. 1, 2). -/
  policeOfficer : Bool
  /-- The body produces, has access to or uses classified data in its work (ZZTP čl. 2). -/
  bodyUsesClassified : Bool
  /-- The officer did not pass the security check (HNK čl. 122 st. 1 tač. l). -/
  checkNotPassed : Bool
  /-- The check was the one on admission to the police (HNK čl. 53a), completed after the officer took up the post. -/
  admissionCheck : Bool
  /-- A final decision of the competent body found a security obstacle for the work the check was made for (ZZTP čl. 32 st. 2). -/
  obstacleFinal : Bool
  /-- The person had access, the clearance was withdrawn, and that decision is final (ZZTP čl. 61 st. 1, 58 st. 3). -/
  clearanceWithdrawn : Bool
  /-- A similar vacant post for which the found obstacle is no bar exists in the same body. -/
  vacantHere : Bool
  /-- Such a post exists in another institution. -/
  vacantElsewhere : Bool
  deriving DecidableEq, Repr

/-- What becomes of the person. -/
inductive Outcome where
  /-- stays on the post -/
  | stays
  /-- is placed on a vacant post in the same body -/
  | placedHere
  /-- is placed on a vacant post in another institution -/
  | placedElsewhere
  /-- the employment ends, with or without severance pay -/
  | ended (severance : Bool)
  deriving DecidableEq, Repr

/-- The officer's employment in this body has ended. -/
def EndedHere : Outcome → Prop
  | .stays => False
  | .placedHere => False
  | .placedElsewhere => True
  | .ended _ => True

/-- What ZZTP čl. 32 st. 4 and čl. 61 st. 1 both order: placement on a vacant post in the same or another institution; the employment ends
only where there is none, and then with severance pay. -/
def Placement (s : Case) : Outcome → Prop
  | .stays => False
  | .placedHere => s.vacantHere = true
  | .placedElsewhere => s.vacantElsewhere = true
  | .ended sev => s.vacantHere = false ∧ s.vacantElsewhere = false ∧ sev = true

/-- HNK čl. 122 st. 1 tač. l with st. 4 (quoted above).

Conditions encoded: a police officer of the canton; the security check not passed. Compliant: the officer's employment in the body ends. `enacted` is
the day 12/25, which added the point, entered into force. -/
def dismissal : Norm Case Outcome :=
  { source := cantonSource "čl. 122 st. 1 tač. l"
    enacted := 20250814
    scope := fun s => s.policeOfficer = true ∧ s.checkNotPassed = true
    deontic := .duty fun _ c => EndedHere c }

/-- ZZTP čl. 32 st. 4 with st. 2, čl. 33 st. 2 a and čl. 2 (quoted above).

Conditions encoded: a body that uses classified data; a police officer (checked under čl. 33 st. 2 whether or not the body is on the list
of čl. 30 st. 2); a final decision on a security obstacle. -/
def surplusObstacle : Norm Case Outcome :=
  { source := stateSource "čl. 32 st. 4"
    enacted := 20050817
    scope := fun s => s.bodyUsesClassified = true ∧ s.policeOfficer = true ∧ s.obstacleFinal = true
    deontic := .duty Placement }

/-- ZZTP čl. 61 st. 1 with čl. 2 (quoted above).

Conditions encoded: a body that uses classified data; the clearance of a person with access withdrawn by a final decision. -/
def surplusWithdrawn : Norm Case Outcome :=
  { source := stateSource "čl. 61 st. 1"
    enacted := 20050817
    scope := fun s => s.bodyUsesClassified = true ∧ s.clearanceWithdrawn = true
    deontic := .duty Placement }

/-- With a vacant post in the same body and none elsewhere, no outcome both ends the employment there and places the person. -/
theorem clash_vacant_here (s : Case) (h : s.vacantHere = true) (he : s.vacantElsewhere = false) (c : Outcome) :
    ¬ (EndedHere c ∧ Placement s c) := by
  intro ⟨h₁, h₂⟩
  cases c with
  | stays => exact h₁
  | placedHere => exact h₁
  | placedElsewhere => exact Bool.noConfusion (he.symm.trans h₂)
  | ended sev => exact Bool.noConfusion (h.symm.trans h₂.1)

/-- Witness: a serving officer whose post needs access to data of the degree TAJNO. The extended check ends with a final decision that there is a
security obstacle, so the check is not passed. A similar post that needs no such check is vacant in the same police body, none in another
institution. -/
def witness : Case :=
  { policeOfficer := true, bodyUsesClassified := true, checkNotPassed := true, admissionCheck := false, obstacleFinal := true,
    clearanceWithdrawn := false, vacantHere := true, vacantElsewhere := false }

/-- The commissioner must end the employment because the check was not passed. The state law orders the same officer placed on the vacant post and lets
the employment end only where there is none. -/
theorem conflict : GenuineConflict dismissal surplusObstacle :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    clash_vacant_here witness rfl rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same person whose clearance was withdrawn after a repeated check (ZZTP čl. 58 st. 3, 61 st. 1). -/
def witnessWithdrawn : Case := { witness with clearanceWithdrawn := true }

theorem conflict_withdrawn : GenuineConflict dismissal surplusWithdrawn :=
  ⟨witnessWithdrawn, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    clash_vacant_here witnessWithdrawn rfl rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The reading of ZZTP čl. 32 st. 3 and čl. 87 st. 2 not followed: if a precedence clause of the state law reached the cantonal ground, the pair
would still be unsettled, since such a clause orders only norms of one legal order. -/
theorem conflict_if_state_clause_reaches : GenuineConflict dismissal { surplusObstacle with overrides := fun _ => True } :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    clash_vacant_here witness rfl rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The reading of tač. l not followed: only the check on admission. -/
def dismissalAdmission : Norm Case Outcome :=
  { dismissal with scope := fun s => s.policeOfficer = true ∧ s.checkNotPassed = true ∧ s.admissionCheck = true }

/-- An officer who took up the post before the check on admission was completed. -/
def witnessAdmission : Case := { witness with admissionCheck := true }

theorem conflict_if_admission_only : GenuineConflict dismissalAdmission surplusObstacle :=
  ⟨witnessAdmission, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    clash_vacant_here witnessAdmission rfl rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: with a vacant post in another institution only, moving the person there honours both laws, on the mild reading of 'prestaje'. -/
theorem no_collision_if_post_elsewhere (s : Case) (h : s.vacantElsewhere = true) : ¬ Collide dismissal surplusObstacle s :=
  fun ⟨_, _, hc⟩ => hc .placedElsewhere ⟨trivial, h⟩

/-- Control: with no vacant post anywhere both laws end the employment. The cantonal law is silent on severance for this ground and does not
forbid it, so ending it with the severance the state law orders honours both. -/
theorem no_collision_if_no_post (s : Case) (h : s.vacantHere = false) (he : s.vacantElsewhere = false) :
    ¬ Collide dismissal surplusObstacle s :=
  fun ⟨_, _, hc⟩ => hc (.ended true) ⟨trivial, h, he, rfl⟩

end BihLaw.Findings.Bih1760
