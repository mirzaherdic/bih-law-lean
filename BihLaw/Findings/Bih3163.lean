import BihLaw.Defeasible

/-!
# BIH-3163: member of the High Judicial and Prosecutorial Council with a 'minimal' conflict of interest: asked by the Council to go on (Poslovnik VSTV čl. 32u st. 4) vs barred from debate and decision (state Zakon o sprečavanju sukoba interesa čl. 9 st. 2)

Formalized in MH-2179.

* Poslovnik čl. 32u st. 4: 'U slučaju dvojbe o postojanju sukoba interesa, član Vijeća je dužan zatražiti mišljenje Vijeća … Ukoliko Vijeće smatra da ne postoji osnov za izuzeće ili da se radi o minimalnom sukobu interesa, Vijeće može od
  člana Vijeća zatražiti da nastavi učestvovati u postupku iz kojeg se izuzeo.' St. 3: in an appointment the member always withdraws where the candidate is from the same court, office or bar (čl. 32s st. 1 tač. c, e).
* Zakon o sprečavanju sukoba interesa (18/24) čl. 9 st. 2: 'Nosiocu javne funkcije zabranjeno je preduzimanje bilo koje službene radnje, učestvovanje u raspravi, glasanju ili odlučivanju o pitanju koje je u vezi s ličnim i finansijskim
  interesom njega ili povezanog lica.' St. 3: not for laws and general acts. Čl. 4 tač. f: a 'finansijski interes' is one that brings more than 1.000 KM a year, or a share worth at least 10.000 KM; tač. g: 'lični interes' is any benefit.

**'Ličnim i finansijskim'** is taken in the narrow sense: the interest is both. So the law has a threshold of its own, and the witness is above it.

**'Minimalni sukob interesa'** is an `OpenTerm`: the rules do not define it and the Council decides. The theorem takes it as determined. If an interest above the law's threshold can never be 'minimal', nothing collides (`apart_if_minimal_below_threshold`).

**Whom the law on conflict of interest covers.** As in BIH-3159: on its words (čl. 4 tač. a 'izabrano ili imenovano lice', tač. m every institution founded by a law of BiH) the members of the Council too. A sign against: čl. 35 st. 8 with čl. 4 tač. k.
Here the result depends on it: if they are outside, nothing collides (`apart_if_outside`).

**Is the request more than a waiver?** A freedom an act gives from its own ban is no right against another law (BIH-3159, 3160, rejected). Čl. 32u st. 4 is not worded as an exception: it lets the Council ask for the very act the law forbids, and the member
must carry out the decisions of the Council (čl. 32j st. 2 tač. a). So it is taken as allowing the participation. The reading not taken: st. 4 only lifts the duty of the rules themselves to withdraw (čl. 32u st. 1), and the member still keeps the law;
then nothing collides (`apart_if_only_waiver`). No words decide.

**Priority.** A bylaw against a law of the same order: *lex superior* names the law as the norm to apply (`law_prevails`) and does not settle the collision (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih3163

open BihLaw

def rules (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, 26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26",
    article }

def conflictLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o sprečavanju sukoba interesa u institucijama na nivou Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 18/24", article }

inductive Role where
  | councilMember
  /-- another elected or appointed person of the state level -/
  | otherOfficial
  deriving DecidableEq, Repr

/-- A person and a question to be decided by the body they sit in. -/
structure Case where
  role : Role
  /-- the person stepped out of the procedure and asked the body for its opinion -/
  steppedOut : Bool
  /-- the body finds no ground for recusal at all -/
  noGroundFound : Bool
  /-- an appointment with a candidate from the same court, office or bar (čl. 32s st. 1 tač. c, e) -/
  sameInstitution : Bool
  /-- the question is connected with a 'lični interes' of the person or a connected person -/
  personalInterest : Bool
  /-- and that interest is a 'finansijski interes' (čl. 4 tač. f) -/
  financialInterest : Bool
  /-- a law or another general act is debated -/
  generalAct : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  /-- takes part in the debate and the vote, as the Council asked -/
  | goesOn
  | staysOut
  deriving DecidableEq, Repr

def minimal : OpenTerm Case :=
  { term := "minimalnom sukobu interesa"
    source := rules "čl. 32u st. 4"
    decidedBy := "the High Judicial and Prosecutorial Council"
    why := "the rules of procedure do not say when a conflict of interest is minimal" }

/-- Čl. 32u st. 3: the member withdraws in every case. -/
def alwaysWithdraws : Exception Case :=
  { source := rules "čl. 32u st. 3", holds := fun c => c.sameInstitution = true }

/-- Čl. 32u st. 4 (quoted above). Conditions: a member of the Council who stepped out; the Council finds no ground for recusal or a minimal conflict. Allowed: to go on at the Council's request. -/
def askedToGoOn : Norm Case Conduct :=
  { source := rules "čl. 32u st. 4"
    scope := fun c => c.role = .councilMember ∧ c.steppedOut = true ∧ (c.noGroundFound = true ∨ minimal.Holds c)
    exceptions := [alwaysWithdraws]
    deontic := .permission fun _ a => a = .goesOn }

/-- Čl. 9 st. 3. -/
def generalActs : Exception Case :=
  { source := conflictLaw "čl. 9 st. 3", holds := fun c => c.generalAct = true }

/-- Čl. 9 st. 2 with čl. 4 tač. a, f, g (quoted above). Conditions: an elected or appointed person of the state level (both roles); a question connected with a personal and financial interest. Compliant: stays out. -/
def ban : Norm Case Conduct :=
  { source := conflictLaw "čl. 9 st. 2"
    scope := fun c => c.personalInterest = true ∧ c.financialInterest = true
    exceptions := [generalActs]
    deontic := .duty fun _ a => a = .staysOut }

/-- The member elected by the House of Representatives, who is no lawyer, lets an office to a lawyer for 150 KM a month. The lawyer applies for the post of a judge and would give up the office if appointed. -/
def lease : Case :=
  { role := .councilMember, steppedOut := true, noGroundFound := false, sameInstitution := false, personalInterest := true, financialInterest := true, generalAct := false }

theorem asked_applies (h : Determined [minimal] lease) : askedToGoOn.applies lease :=
  ⟨⟨rfl, rfl, Or.inr (h _ (List.mem_singleton.2 rfl))⟩, fun e he => by rw [List.mem_singleton.1 he]; exact fun h => Bool.noConfusion h⟩

theorem ban_applies : ban.applies lease :=
  ⟨⟨rfl, rfl⟩, fun e he => by rw [List.mem_singleton.1 he]; exact fun h => Bool.noConfusion h⟩

/-- Witness: `lease`. The rent is 1.800 KM a year, so the appointment touches a personal and financial interest of the member, and the law forbids taking part. If the Council determines that the conflict is minimal, the rules let it ask the member to go on. -/
theorem conflict (h : Determined [minimal] lease) : GenuineConflict askedToGoOn ban :=
  ⟨lease, ⟨asked_applies h, ban_applies, .goesOn, rfl, fun h => Conduct.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails (h : Determined [minimal] lease) : Prevails ban askedToGoOn lease :=
  (superior_beats_posterior (a := ban) (b := askedToGoOn) rfl (by decide) (fun h => h) (fun h => h) ban_applies (asked_applies h)).2

/-! ## The readings not taken -/

/-- The members of the Council outside the law on conflict of interest. -/
def banForOthers : Norm Case Conduct := { ban with scope := fun c => ban.scope c ∧ c.role = .otherOfficial }

theorem apart_if_outside (c : Case) : ¬ Collide askedToGoOn banForOthers c :=
  fun h => Role.noConfusion (h.1.1.1.symm.trans h.2.1.1.2)

/-- The Council may find a conflict minimal, or no ground for recusal, only below the law's threshold. -/
theorem apart_if_minimal_below_threshold (c : Case) (hm : minimal.Holds c → c.financialInterest = false)
    (hg : c.noGroundFound = true → c.financialInterest = false) : ¬ Collide askedToGoOn ban c := by
  intro h
  have hf : c.financialInterest = true := h.2.1.1.2
  rcases h.1.1.2.2 with h1 | h1
  · exact Bool.noConfusion ((hg h1).symm.trans hf)
  · exact Bool.noConfusion ((hm h1).symm.trans hf)

/-- Čl. 32u st. 1 with st. 4 as no more than its exception: the member stays out unless the Council asked. -/
def ownDutyWithWaiver : Norm Case Conduct :=
  { source := rules "čl. 32u st. 1, 4"
    scope := fun c => c.role = .councilMember
    exceptions := [{ source := rules "čl. 32u st. 4", holds := askedToGoOn.applies }]
    deontic := .duty fun _ a => a = .staysOut }

theorem apart_if_only_waiver (c : Case) : ¬ Collide ownDutyWithWaiver ban c :=
  fun ⟨_, _, h⟩ => h .staysOut ⟨rfl, rfl⟩

end BihLaw.Findings.Bih3163
