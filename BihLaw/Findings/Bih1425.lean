import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1425: civil servant of Unsko-sanski kanton who fails a security check: the employment ends (USK Zakon o državnoj službi čl. 52 tač. n), without severance pay (čl. 54), vs the person is surplus and is placed on a vacant post, and only failing that dismissed, with severance pay (state Zakon o zaštiti tajnih podataka čl. 61 st. 1, 32 st. 4)

Formalized in MH-1030.

USK Zakon o državnoj službi:
* čl. 52: 'Državnom službeniku prestaje radni odnos u organu državne službe u sljedećim slučajevima: … f) prekobrojnošću, … n) kada u
  skladu sa propisima o zaštiti tajnih podataka, nakon izvršenih sigurnosnih provjera, nadležni organ utvrdi da državni službenik ne
  ispunjava uvjete u pogledu rukovanja podacima određenog stepena tajnosti'. Čl. 53 st. 1: the head issues the decision.
* čl. 54: 'Državni službenik ne ostvaruje pravo na otpremninu ukoliko mu u organu državne službe prestane radni odnos, osim u slučajevima
  iz člana 52. tačka b), f) i m)'.
* čl. 46 st. 1: 'Prekobrojnost nastaje isključivo kao posljedica reorganizacije, smanjenja obima poslova organa državne službe ili
  njegovog ukidanja.'

State Zakon o zaštiti tajnih podataka (ZZTP):
* čl. 2: the law binds 'organi uprave na svim drugim nivoima vlasti' that produce, have access to and use such data.
* čl. 58 st. 1, 3: persons with access are checked again every ten or five years; if an obstacle is found the clearance is withdrawn.
* čl. 61 st. 1: 'Kada osobi koja ima pravo pristupa tajnim podacima bude oduzeta dozvola od strane osoba nadležnih za izdavanje dozvole,
  ona se proglašava prekobrojnom, odnosno stavlja na raspolaganje s danom kada odluka … postane konačna. Prekobrojna osoba raspoređuje se
  isključivo na upražnjena radna mjesta u istoj ili drugoj instituciji, u skladu sa Zakonom. U slučaju nemogućnosti raspoređivanja, zbog
  nepostojanja sličnih radnih mjesta, toj osobi prestaje radni odnos uz otpremninu utvrđenu Zakonom.'
* čl. 32 st. 2, 4: the same for a person of čl. 30 st. 1 (a post on which classified data are produced, in a body for intelligence,
  defence or security on the list of the Council of Ministers) for whom a final decision finds a security obstacle.

The two questions of the issue.
* Čl. 87 st. 2 ZZTP: 'Do usaglašavanja zakona iz stava (1) ovog člana trenutno važeći propisi primjenjivat će se uporedo sa Zakonom, a u
  slučaju različitih rješenja, primjenjivat će se odredbe ovoga zakona.' 'Trenutno važeći propisi' are the regulations in force when ZZTP
  entered into force in 2005, and St. 1 gives six months to align them. The cantonal law is of 2017, so the clause does not reach it.
  If it did, it would name the norm to apply, but would not settle a pair of two legal orders (`docs/method/conflicts.md`, on čl. 113 of
  the misdemeanour law): `conflict_if_87_reaches`.
* May tač. n be read as the last step of the state procedure, after placement has failed? No. 'U skladu sa propisima o zaštiti tajnih
  podataka' qualifies the finding ('utvrdi'), not the end of the employment. Tač. n stands beside tač. f (redundancy), čl. 46 st. 1 keeps
  redundancy for other causes, and čl. 54 denies for tač. n the severance that the last step of the state procedure carries. The
  severance clash remains also on that reading (`conflict_severance`: no vacant post).

Modelling choices.
* Situation: a civil servant of the canton with the facts each article names, and whether a similar vacant post without access to
  classified data exists in the same body or in another institution.
* Conduct: what becomes of the person. Čl. 52 ends the employment 'u organu državne službe'. Read most mildly, a move to another
  institution ends it in this body, so it meets čl. 52: with a post elsewhere both laws can be honoured (`no_collision_if_post_elsewhere`).
  The witness has a vacant post in the same body only.
* A person who refuses the placement is not modelled; the state law says nothing of it.
* Priority: two legal orders and no yielding clause (`unsettled_of_order_ne`). Whether the state may regulate employment in cantonal
  bodies is a question of competence and is not decided here.
-/

namespace BihLaw.Findings.Bih1425

open BihLaw

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o državnoj službi u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti tajnih podataka",
    gazette := "Službeni glasnik BiH 54/05, 12/09", article }

/-- A civil servant after a security check. -/
structure Case where
  /-- A civil servant in a body under the cantonal law (USK čl. 1, 2 st. 1). -/
  civilServant : Bool
  /-- The body produces, has access to and uses classified data in its work (ZZTP čl. 2). -/
  bodyUsesClassified : Bool
  /-- After the checks, the competent body found that the person does not meet the conditions for handling data of a certain degree of
  secrecy (USK čl. 52 tač. n). -/
  foundUnfit : Bool
  /-- The person had access, the clearance was withdrawn, and that decision is final (ZZTP čl. 61 st. 1, 58 st. 3). -/
  clearanceWithdrawn : Bool
  /-- The post is one of ZZTP čl. 30 st. 1, in a body on the list of st. 2. -/
  listedPost : Bool
  /-- A final decision found a security obstacle (ZZTP čl. 32 st. 2). -/
  obstacleFinal : Bool
  /-- A similar vacant post without access to classified data exists in the same body. -/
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

/-- The employment in this body has ended. -/
def EndedHere : Outcome → Prop
  | .stays => False
  | .placedHere => False
  | .placedElsewhere => True
  | .ended _ => True

/-- What ZZTP čl. 61 st. 1 and čl. 32 st. 4 both order: placement on a vacant post in the same or another institution; the employment ends
only where there is none, and then with severance pay. -/
def Placement (s : Case) : Outcome → Prop
  | .stays => False
  | .placedHere => s.vacantHere = true
  | .placedElsewhere => s.vacantElsewhere = true
  | .ended sev => s.vacantHere = false ∧ s.vacantElsewhere = false ∧ sev = true

/-- USK čl. 52 tač. n with čl. 53 st. 1 (quoted above).

Conditions encoded: a civil servant; after the checks the competent body found the conditions not met. Compliant: the employment in the
body ends. -/
def dismissal : Norm Case Outcome :=
  { source := uskSource "čl. 52 tač. n"
    enacted := 20170816
    scope := fun s => s.civilServant = true ∧ s.foundUnfit = true
    deontic := .duty fun _ c => EndedHere c }

/-- USK čl. 54 with čl. 52 tač. n (quoted above).

Conditions encoded: as `dismissal`; tač. n is not among the points with severance (b, f, m). Compliant: if the employment ends, no
severance pay is granted. -/
def noSeverance : Norm Case Outcome :=
  { source := uskSource "čl. 54"
    enacted := 20170816
    scope := fun s => s.civilServant = true ∧ s.foundUnfit = true
    deontic := .duty fun _ c => c ≠ .ended true }

/-- ZZTP čl. 61 st. 1 with čl. 2 (quoted above).

Conditions encoded: a body that uses classified data; the clearance of a person with access withdrawn by a final decision. -/
def surplusWithdrawn : Norm Case Outcome :=
  { source := stateSource "čl. 61 st. 1"
    enacted := 20050817
    scope := fun s => s.bodyUsesClassified = true ∧ s.clearanceWithdrawn = true
    deontic := .duty Placement }

/-- ZZTP čl. 32 st. 4 with st. 2, čl. 30 st. 1, 2 and čl. 2 (quoted above).

Conditions encoded: a body that uses classified data; a post of čl. 30 st. 1 in a listed body; a final decision on a security obstacle. -/
def surplusObstacle : Norm Case Outcome :=
  { source := stateSource "čl. 32 st. 4"
    enacted := 20050817
    scope := fun s => s.bodyUsesClassified = true ∧ s.listedPost = true ∧ s.obstacleFinal = true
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

/-- Witness: a civil servant of a cantonal body with a clearance; the periodic check (ZZTP čl. 58) finds an obstacle and the clearance is
withdrawn by a final decision. A similar post without access to classified data is vacant in the same body, none in another. The body need
not be on the list of ZZTP čl. 30 st. 2. -/
def witness : Case :=
  { civilServant := true, bodyUsesClassified := true, foundUnfit := true, clearanceWithdrawn := true, listedPost := false,
    obstacleFinal := false, vacantHere := true, vacantElsewhere := false }

/-- The withdrawal after the check is the finding that čl. 52 tač. n names, so the head must end the employment. The state law orders the
same person placed on the vacant post and lets the employment end only where there is none. -/
theorem conflict : GenuineConflict dismissal surplusWithdrawn :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    clash_vacant_here witness rfl rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same under ZZTP čl. 32 st. 4: a post of čl. 30 st. 1 in a listed body, and a final decision on a security obstacle. -/
def witnessObstacle : Case :=
  { witness with clearanceWithdrawn := false, listedPost := true, obstacleFinal := true }

theorem conflict_obstacle : GenuineConflict dismissal surplusObstacle :=
  ⟨witnessObstacle, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    clash_vacant_here witnessObstacle rfl rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- No similar post is vacant anywhere: both laws end the employment. -/
def witnessNoPost : Case := { witness with vacantHere := false }

/-- Then the state law grants severance pay and čl. 54 denies it. This clash does not depend on how tač. n relates to placement. -/
theorem conflict_severance : GenuineConflict noSeverance surplusWithdrawn := by
  refine ⟨witnessNoPost, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  cases c with
  | stays => exact h₂
  | placedHere => exact Bool.noConfusion h₂
  | placedElsewhere => exact Bool.noConfusion h₂
  | ended sev =>
    have hs : sev = true := h₂.2.2
    exact h₁ (by rw [hs])

/-- The reading of ZZTP čl. 87 st. 2 not followed: were its precedence to reach later laws too, the pair would still be unsettled, since an
overriding clause orders only norms of one legal order. -/
theorem conflict_if_87_reaches : GenuineConflict dismissal { surplusWithdrawn with overrides := fun _ => True } :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    clash_vacant_here witness rfl rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: with a vacant post in another institution, moving the person there honours both laws. -/
theorem no_collision_if_post_elsewhere (s : Case) (h : s.vacantElsewhere = true) : ¬ Collide dismissal surplusWithdrawn s :=
  fun ⟨_, _, hc⟩ => hc .placedElsewhere ⟨trivial, h⟩

end BihLaw.Findings.Bih1425
