import BihLaw.Defeasible

/-!
# BIH-3944: a prisoner of the Court of BiH moved to a prison in Republika Srpska: the state minister of justice decides (state law on the execution of sanctions čl. 185 st. 1, 2) vs only with the consent of the RS minister of justice (RS law on the execution of sanctions čl. 243 st. 4)

Formalized in MH-2636.

**The state law** (Službeni glasnik BiH 22/16, official consolidated text).
* Čl. 185 st. 1: 'Upravnik zavoda može predložiti premještaj zatvorenika u drugi zavod u entitetu u kome zatvorenik ima prebivalište, odnosno boravište radi efikasnije realizacije tretmana ili kada je to neophodno iz sigurnosnih razloga.'
* St. 2: 'Ministar pravde može donijeti odluku o premještaju i bez prijedloga upravnika zavoda.' (Čl. 184 st. 2, on a transfer the prisoner asks for: 'O premještaju zatvorenika odlučuje ministar pravde uz pribavljeno mišljenje zavoda.')
* Čl. 1 st. 6: sanctions of the Court of BiH are executed under this law 'čak i kada se služe u entitetskom zavodu'. Čl. 2 tač. k: the ministry of justice is that of BiH.

**The RS law** (63/18, 55/23, 29/26; čl. 243 as replaced by 29/26 čl. 13). Čl. 243 st. 4: 'Rješenje o premještaju zatvorenika Ministarstva pravde Bosne i Hercegovine i Pravosudne komisija Brčko Distrikta Bosne i Hercegovine donosi se uz saglasnost ministra, kojom se određuje
u koju Ustanovu se zatvorenik može premjestiti na izdržavanje kazne zatvora u Republici Srpskoj.' 'Ministar' is the RS minister of justice, 'Ustanova' a prison of Republika Srpska.

**What collides.** The state minister's decision to move the prisoner to a named prison in Republika Srpska without the RS minister's consent: the state law allows it, the RS law forbids it. The clash is plainest where the RS minister refuses or names another prison.

**Readings.**
1. *The state law is silent on the consent of others.* If its permission leaves room for conditions of other laws, nothing collides: `no_collision_if_silence_leaves_room`. That is the main objection. Taken: a full rule, because čl. 184 and 185 state who decides, on what grounds and what must be heard before (an opinion
  of the prison, or nothing), and because the same law writes the consent of an entity's ministry where it wants one (čl. 214 st. 2, 3, on juveniles). An inference.
2. *Čl. 243 st. 5 of the RS law* applies the state law 'na izvršenje kazne zatvora' imposed by the Court of BiH. If it displaced st. 4, nothing would collide (`no_collision_if_st5_displaces`); but st. 4 names the ministry of BiH and would be empty for it.
3. *Čl. 2 of the RS law* applies it to persons in its prisons 'ako drugim zakonom nije drugačije propisano'. Čl. 243 st. 4 speaks to the ministry of BiH about a prisoner who is not there yet, and the clause would empty it as well. If it did reach st. 4, the state law would prevail: `settled_if_clause_of_article_2_reaches`.
4. *First sending* (RS čl. 243 st. 2 against state čl. 60, 137, 257) is not claimed: the Court sends, the ministry may designate the institution, and čl. 257 is transitional, so the state law does not say as clearly who chooses the prison.
5. *Čl. 243 st. 7* speaks of an agreement of the ministries, but on the means for the execution, not on the consent.

**Open terms.** The grounds of čl. 185 st. 1 are for the state minister to assess; the theorem supposes that the transfer is necessary for reasons of security.

**Priority.** Laws of two legal orders: neither *specialis* nor *posterior* reaches across them.
-/

namespace BihLaw.Findings.Bih3944

open BihLaw

/-- A prisoner serving a sentence of the Court of BiH, whom the state minister of justice considers moving. -/
structure Prisoner where
  /-- the prison the person is to be moved to is in Republika Srpska -/
  toRS : Bool
  /-- that prison is in the entity where the person has their residence -/
  inEntityOfResidence : Bool
  deriving Repr

/-- What the state minister does. -/
structure Act where
  /-- the minister decides on the transfer to that prison -/
  decision : Bool
  /-- the RS minister consented to it -/
  consent : Bool
  deriving Repr

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera",
    gazette := "Službeni glasnik BiH 22/16 (prečišćeni tekst: 12/10, 100/13)", article }

def rsLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26", article }

/-- `Holds`: the transfer serves the treatment better. -/
def betterTreatment : OpenTerm Prisoner :=
  { term := "radi efikasnije realizacije tretmana", source := stateLaw "čl. 185 st. 1"
    decidedBy := "the Minister of Justice of BiH", why := "the law gives no criteria" }

/-- `Holds`: the transfer is necessary for reasons of security. -/
def securityReasons : OpenTerm Prisoner :=
  { term := "kada je to neophodno iz sigurnosnih razloga", source := stateLaw "čl. 185 st. 1"
    decidedBy := "the Minister of Justice of BiH", why := "the law gives no criteria" }

/-- State law čl. 185 st. 1, 2 (quoted above): another prison in the entity of residence, on one of the two grounds. Allows: the state minister's decision on the transfer. -/
def ministerMayMove : Norm Prisoner Act :=
  { source := stateLaw "čl. 185 st. 1, 2"
    scope := fun s => s.inEntityOfResidence = true ∧ (betterTreatment.Holds s ∨ securityReasons.Holds s)
    deontic := .permission fun _ c => c.decision = true }

/-- RS law čl. 243 st. 4 (quoted above): a transfer to a prison of Republika Srpska. Compliant: no decision without the RS minister's consent. -/
def consentNeeded : Norm Prisoner Act :=
  { source := rsLaw "čl. 243 st. 4"
    scope := fun s => s.toRS = true
    deontic := .duty fun _ c => c.decision = true → c.consent = true }

/-- A prisoner with residence in Republika Srpska, to be moved to a prison there. -/
def witness : Prisoner := { toRS := true, inEntityOfResidence := true }

/-- The decision made without the consent. -/
def withoutConsent : Act := { decision := true, consent := false }

theorem unsettled : ¬ Settled ministerMayMove consentNeeded ∧ ¬ Settled consentNeeded ministerMayMove :=
  unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)

/-- The witness in words: a prisoner of the Court of BiH with residence in Republika Srpska must be moved for reasons of security, and the state minister of justice decides on a prison there; the RS minister has refused. The prison is in the entity of residence and security requires the transfer, so the state law lets
the minister decide, even without a proposal of the director. The decision moves a prisoner to a prison of Republika Srpska, so the RS law forbids it without the consent. -/
theorem conflict (h : Determined [securityReasons] witness) : GenuineConflict ministerMayMove consentNeeded :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (h _ (by simp))⟩, Norm.applies_of_no_exceptions rfl rfl,
    withoutConsent, rfl, fun hd => Bool.noConfusion (hd rfl)⟩, unsettled⟩

/-! ## Controls -/

/-- A transfer to a prison outside Republika Srpska needs no such consent. -/
theorem no_collision_outside_rs (s : Prisoner) (h : s.toRS = false) : ¬ Collide ministerMayMove consentNeeded s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1)

/-- Reading 1: the permission leaves room for the condition of the other law. -/
def ministerMayMoveSubjectToOthers : Norm Prisoner Act :=
  { ministerMayMove with deontic := .permission fun s c => c.decision = true ∧ (s.toRS = true → c.consent = true) }

theorem no_collision_if_silence_leaves_room (s : Prisoner) : ¬ Collide ministerMayMoveSubjectToOthers consentNeeded s := by
  intro ⟨_, hb, _, ha, hn⟩
  exact hn fun _ => ha.2 hb.1

/-- Reading 2: čl. 243 st. 5 takes every sentence of the Court of BiH out of st. 4. -/
def consentUnlessSt5 : Norm Prisoner Act :=
  { consentNeeded with exceptions := [{ source := rsLaw "čl. 243 st. 5", holds := fun _ => True }] }

theorem no_collision_if_st5_displaces (s : Prisoner) : ¬ Collide ministerMayMove consentUnlessSt5 s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, trivial⟩

/-- Reading 3: the clause of čl. 2 reaches čl. 243 st. 4 and takes in a law of the state. -/
def consentYielding : Norm Prisoner Act :=
  { consentNeeded with yields := fun src => src.jurisdiction = .state }

theorem settled_if_clause_of_article_2_reaches : Settled ministerMayMove consentYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, fun β hp => ?_⟩
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih3944
