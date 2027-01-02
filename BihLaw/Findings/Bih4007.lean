import BihLaw.Findings.Bih3999

/-!
# BIH-4007: a weapon owner in Županija Zapadnohercegovačka convicted of a listed offence, also with a fine or a suspended sentence, loses the weapon papers and is refused an approval (Zakon o oružju i streljivu čl. 12 st. 1 tač. b, čl. 25 st. 1, čl. 54 st. 1) vs no legal consequence can follow a fine or a suspended sentence, and a ban on acquiring a permit lasts at most ten years (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. c, čl. 119 st. 2)

Formalized in MH-3530, with the shared model of BIH-3999 (`BihLaw/Findings/Bih3999.lean`: the situation type, the federal norms with their quotes, the answers
to the common questions, the readings not taken). This module adds what the two laws with a **list of offences** (this one and BIH-4008) need: the kind of offence.

**The cantonal law.** Zakon o oružju i streljivu, Narodne novine Županije Zapadnohercegovačke 5/17, 16/18, 9/19, 2/21.
* čl. 12 st. 1 tač. b: 'da nije pravomoćno osuđen, odnosno da nije pokrenut kazneni postupak za kaznena dijela protiv: integriteta BiH i ustavnog ustrojstva
  Federacije, kaznena djela protiv čovječnosti i vrijednosti zaštićenih međunarodnim pravom, kaznena djela protiv života i tijela, kaznena djela protiv opće
  sigurnosti ljudi i imovine, kaznena djela protiv zdravlja ljudi koje se odnose na neovlaštenu proizvodnju i stavljanje u promet opojnih droga, te posjedovanje i
  omogućavanje uživanja opojnih droga, kaznena djela protiv okoliša koje se odnosi na mučenje i ubijanje životinja i protuzakonit lov, te kaznena djela koja u sebi
  sadrže elemente nasilja, a sadržani su u kaznenim djelima protiv imovine, slobode i prava čovjeka i građanina, spolne slobode i ćudoređa, braka, obitelji i
  mladeži, pravosuđa, javnog reda i pravnog prometa, službene dužnosti, Oružanih snaga BiH'.
* čl. 23 st. 1: who applies with a valid weapon document has no general or special conditions checked but the reason.
* čl. 25 st. 1: 'Policijska uprava odbit će rješenjem zahtjev za izdavanje odobrenja … ako ne ispunjava uvjete za nabavu oružja propisane ovim Zakonom.'
* čl. 54 st. 1: 'Oružje i streljivo, kao i isprave o oružju, oduzet će se rješenjem od fizičke osobe ako prestanu ispunjavati uvjete utvrđene u članku 12. stavak (1)
  točke b), …'.
* čl. 2: the law does not cover members of the named services.

**No claim on an unused approval**: the law has no article that withdraws one after a conviction.

Modelling choices.
* 'Nije osuđen, odnosno da nije pokrenut postupak': neither the one nor the other. Were it read as 'or', `Bih3999.literal_or_does_not_reach` would hold here too.
* The list is modelled by the three groups the witnesses need: an offence against life and body, an offence with violence against property, and every other offence on
  the list; the rest is `unlisted`. No listed offence is a traffic offence ('sigurnost javnog prometa' is a chapter of its own), so nothing more is left out.
* KZ itself expects consequences only for 'određena krivična djela' (čl. 117 st. 1), so the list honours it. What collides is the missing limit of sanction and time.

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih4007

open BihLaw Bih1792 Bih3999

/-! ## Shared with BIH-4008 -/

/-- The kind of offence, as the two lists need it. -/
inductive Kind where
  /-- 'protiv života i tijela'. -/
  | lifeAndBody
  /-- 'koja u sebi sadrže elemente nasilja, a sadržani su u kaznenim djelima protiv imovine' (robbery). -/
  | propertyWithViolence
  /-- Any other offence on the list. -/
  | otherListed
  /-- An offence not on the list (plain theft, a traffic offence). -/
  | unlisted
  deriving Repr, DecidableEq

def Listed (k : Kind) : Prop := k ≠ .unlisted

/-- A convicted person with the kind of the offence and what BIH-4008 čl. 42 st. 2 asks. -/
structure Offender where
  person : Person
  kind : Kind
  /-- 'delikti s blažim posljedicama'. -/
  milderResults : Bool
  /-- 'povratnik'. -/
  repeatOffender : Bool
  deriving Repr

/-- A norm on persons read on offenders, with a further condition `L` and further exceptions. -/
def onOffender {C : Type} (n : Norm Person C) (L : Offender → Prop := fun _ => True) (ex : List (Exception Offender) := []) : Norm Offender C :=
  { source := n.source
    enacted := n.enacted
    scope := fun o => n.scope o.person ∧ L o
    exceptions := ex ++ n.exceptions.map fun x => { source := x.source, holds := fun o => x.holds o.person }
    overrides := n.overrides
    yields := n.yields
    outranks := n.outranks
    deontic := match n.deontic with
      | .duty f => .duty fun o m => f o.person m
      | .permission f => .permission fun o m => f o.person m }

theorem onOffender_applies {C : Type} {n : Norm Person C} {L : Offender → Prop} {ex : List (Exception Offender)} {o : Offender}
    (h : n.applies o.person) (hL : L o) (hx : ∀ e ∈ ex, ¬ e.holds o) : (onOffender n L ex).applies o := by
  refine ⟨⟨h.1, hL⟩, fun e he => ?_⟩
  rcases List.mem_append.1 he with he | he
  · exact hx e he
  · obtain ⟨x, hx', rfl⟩ := List.mem_map.1 he
    exact h.2 x hx'

/-- The cantonal condition: a listed offence. -/
def ListedCase (o : Offender) : Prop := Listed o.kind

theorem clash_onOffender {C : Type} {a b : Norm Person C} {L M : Offender → Prop} {ex ey : List (Exception Offender)} {o : Offender}
    (h : Deontic.Clash a.deontic b.deontic o.person) : Deontic.Clash (onOffender a L ex).deontic (onOffender b M ey).deontic o := by
  cases ha : a.deontic <;> cases hb : b.deontic <;> simp only [onOffender, ha, hb, Deontic.Clash] at h ⊢ <;> exact h

/-- A conflict with a cantonal norm on persons stays one when that norm asks for a listed offence of kind `k`: the same person, convicted of such an offence. -/
theorem lift {C : Type} {a b : Norm Person C} {ex : List (Exception Offender)} (canton : String) (k : Kind) (hk : Listed k) (milder again : Bool)
    (ha : a.source.jurisdiction = .fbih) (hya : ¬ a.yields b.source) (hb : b.source.jurisdiction = .canton canton) (hyb : ¬ b.yields a.source)
    (hx : ∀ p, ∀ e ∈ ex, ¬ e.holds ⟨p, k, milder, again⟩) (h : GenuineConflict a b) :
    GenuineConflict (onOffender a) (onOffender b ListedCase ex) := by
  obtain ⟨p, ⟨h1, h2, h3⟩, _⟩ := h
  exact ⟨⟨p, k, milder, again⟩,
    ⟨onOffender_applies h1 trivial (fun _ h => nomatch h), onOffender_applies h2 hk (hx p), clash_onOffender h3⟩,
    unsettled_of_order_ne (by show a.source.jurisdiction ≠ b.source.jurisdiction; rw [ha, hb]; exact Jurisdiction.noConfusion) hya hyb⟩

/-- Nothing more is left out: no listed offence is a traffic offence. -/
def Nothing (_ : Traffic) : Prop := False

/-- If a loss the police must carry out were no legal consequence of the conviction, or KZ did not address cantonal laws, nothing would collide. -/
theorem no_conflict_otherwise (r : Reading) (hr : ¬ (r.addressesCantons = true ∧ r.isConsequence = true)) (n : Norm Offender Measure) :
    ¬ GenuineConflict (onOffender (noLossUnder r)) n :=
  fun ⟨_, h, _⟩ => hr ⟨h.1.1.1.1, h.1.1.1.2.1⟩

/-! ## BIH-4007: Županija Zapadnohercegovačka -/

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o oružju i streljivu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 5/17, 16/18, 9/19, 2/21", article }

/-- čl. 54 st. 1 with čl. 12 st. 1 tač. b. Conditions: the owner has the papers; convicted since, of a listed offence. Exception: čl. 2. -/
def papersTaken : Norm Offender Measure := onOffender (loss (zzh "čl. 54 st. 1") (zzh "čl. 2") .weaponPapers (NotMet Nothing)) ListedCase

/-- čl. 25 st. 1 with čl. 12 st. 1 tač. b. Conditions: an application; convicted of a listed offence. Exceptions: čl. 2, čl. 23 st. 1. -/
def applicationRefused : Norm Offender Decision :=
  onOffender (refusal (zzh "čl. 25 st. 1") (zzh "čl. 2") (NotMet Nothing) [unchecked (zzh "čl. 23 st. 1")]) ListedCase

/-- The witness in words: the adult holder of valid weapon papers gets a suspended sentence for grave bodily injury by negligence (KZ čl. 172 st. 5, 'kaznom zatvora
do tri godine'), an offence against 'život i tijelo'; the judgment has just become final and nothing else speaks against them. Čl. 54 st. 1 orders the papers
taken because čl. 12 st. 1 tač. b is no longer met; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. c lets no such consequence follow a suspended sentence. -/
theorem conflict : GenuineConflict (onOffender noLoss) papersTaken :=
  lift "Zapadnohercegovački" .lifeAndBody (by simp [Listed]) false false rfl id rfl id (fun _ _ h => nomatch h)
    (owner_conflict "Zapadnohercegovački" rfl id .weaponPapers .suspended trivial (by decide))

/-- The same holder fined for light bodily injury (KZ čl. 173 st. 1, 'novčanom kaznom ili kaznom zatvora do jedne godine'). -/
theorem conflict_fine : GenuineConflict (onOffender noLoss) papersTaken :=
  lift "Zapadnohercegovački" .lifeAndBody (by simp [Listed]) false false rfl id rfl id (fun _ _ h => nomatch h)
    (owner_conflict "Zapadnohercegovački" rfl id .weaponPapers .fine trivial (by decide))

/-- A person without weapon papers, fined for light bodily injury, paid the fine a year ago and applies for an approval. -/
theorem conflict_refusal_after_fine : GenuineConflict (onOffender (onPerson noConsequence)) applicationRefused :=
  lift "Zapadnohercegovački" .lifeAndBody (by simp [Listed]) false false rfl id rfl id (fun _ _ h => nomatch h)
    (refusal_after_fine "Zapadnohercegovački" rfl id (unchecked_fails _ _))

/-- A person without weapon papers who served six years for robbery (an offence against property with violence) eleven years ago applies for an approval; whether
or not the bar is a legal consequence. -/
theorem conflict_refusal_after_prison (isConsequence : Bool) :
    GenuineConflict (onOffender (onPerson (rehabilitationUnder ⟨isConsequence, true⟩))) applicationRefused :=
  lift "Zapadnohercegovački" .propertyWithViolence (by simp [Listed]) false false rfl id rfl id (fun _ _ h => nomatch h)
    (refusal_after_prison isConsequence "Zapadnohercegovački" rfl id (unchecked_fails _ _))

/-- An offence not on the list takes no papers. -/
theorem unlisted_not_reached {o : Offender} (h : o.kind = .unlisted) : ¬ papersTaken.applies o :=
  fun ha => ha.1.2 h

end BihLaw.Findings.Bih4007
