import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0803: an urgent conflict of competence between the ŽZH Ministry of Internal Affairs and the Federal Ministry: the cantonal minister's decision applies (Zakon o unutarnjim poslovima čl. 9) vs the federal minister's decision applies (FBiH Zakon o unutrašnjim poslovima čl. 6 st. 2)

Formalized in MH-807.

The texts.
* Zakon o unutarnjim poslovima (Narodne novine Županije Zapadnohercegovačke 12/03, 1/04 – ispravka, 16/08, 14/16, 15/21;
  amendments applied in `corpus/`, none of which touches čl. 9), čl. 9: 'U slučaju sukoba ovlasti između Ministarstva i
  Ministarstva Federacije ako je neophodno hitno postupanje, do odluke Vlade Federacije primjenjivat će se odluka koju
  donese ministar unutarnjih poslova u Vladi Županije Zapadnohercegovačke (u daljnjem tekstu: Ministar).'
* Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine (Službene novine Federacije BiH 81/14), čl. 6 st. 1: 'U
  slučaju sukoba nadležnosti u obavljanju poslova iz člana 3. st. (2) i (3) ovog zakona između Federalnog ministarstva i
  kantonalnog ministarstva, Ustavni sud Federacije Bosne i Hercegovine riješit će to svojom odlukom.' st. 2: 'Ako je
  potrebno hitno postupiti radi sprečavanja nastanka neotklonjivih štetnih posljedica, do odluke Ustavnog suda Federacije
  Bosne i Hercegovine primjenjivat će se odluka koju donese ministar.' There 'ministar' is the federal minister (čl. 3 st. 3).

Why the two meet. Čl. 9 covers every conflict of competence between the two ministries; čl. 6 those over the shared tasks of
its čl. 3 st. 2 and 3. Some tasks are on both lists: 'prijevoz opasnih materija' is shared under 81/14 čl. 3 st. 2, and čl. 10
of the cantonal law gives the ŽZH Ministry 'nadzor nad prijevozom eksplozivnih i drugih opasnih tvari'.

Why the decisions are part of the situation. Each law gives its own minister the interim decision and says that this decision
is the one applied. Neither asks for the other minister's agreement, so both can be adopted lawfully under the law that
provides for each, and in a conflict of competence they will usually differ. The ŽZH Ministry then has two decisions, and
each law tells it to apply another one. (In BIH-0716 and BIH-0810 the appointing side could bring about proposals that meet
both laws; here no rule lets the addressee make the decisions agree.) Where they do agree, nothing collides
(`no_collision_same`).

No clause of the cantonal law yields. Čl. 8 has the Ministry apply federal laws directly 'Kada je Ministarstvu preneseno
obavljanje poslova iz ovlasti Federacije', i.e. for transferred tasks, and čl. 36 names the constitutions, 'županijskim i drugim
propisima' and 'ovom Zakonu' side by side as the basis of the relations between the ministries; neither puts čl. 9 behind the
federal law. Two legal orders, no yielding clause: `unsettled_of_order_ne`. The Hercegovačko-neretvanski counterpart, BIH-0780
(MH-793), reaches the same result on another collision: there both laws name the federal minister, and differ on the end.

Not claimed. After the Constitutional Court has decided and before the Government of the Federation has, čl. 9 read alone
would keep the interim decision going. One may say that there is no 'sukob ovlasti' left by then, so the theorem does not use
that case: in the witness neither the Court nor the Government has decided.
-/

namespace BihLaw.Findings.Bih0803

/-- The two ministries that claim the task. -/
inductive Ministry where
  | cantonal
  | federal
  deriving DecidableEq, Repr

/-- A task of internal affairs in Zapadnohercegovački kanton, between the ŽZH Ministry and the Federal Ministry. -/
structure Dispute where
  /-- There is a conflict of competence between the two ministries ('sukob ovlasti', 'sukob nadležnosti'). -/
  conflict : Bool
  /-- The task is one of 81/14 čl. 3 st. 2 and 3 (shared competence of the Federation and the cantons). -/
  sharedTask : Bool
  /-- The Government of the Federation has decided (čl. 9: 'do odluke Vlade Federacije'). -/
  governmentDecided : Bool
  /-- The Constitutional Court of the Federation has decided (čl. 6 st. 2: 'do odluke Ustavnog suda'). -/
  courtDecided : Bool
  /-- To which ministry the cantonal minister's interim decision gives the task, if one was adopted. -/
  cantonalMinister : Option Ministry
  /-- To which ministry the federal minister's interim decision gives the task, if one was adopted. -/
  federalMinister : Option Ministry
  deriving Repr

def zzhSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o unutarnjim poslovima",
    gazette := "Narodne novine Županije Zapadnohercegovačke 12/03, 1/04 (ispravka), 16/08, 14/16, 15/21",
    article := "čl. 9" }

def fbihSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 81/14", article := "čl. 6 st. 2" }

/-- ŽZH čl. 9: 'ako je neophodno hitno postupanje'. -/
def urgentCantonal : OpenTerm Dispute :=
  { term := "neophodno hitno postupanje", source := zzhSource
    decidedBy := "the cantonal minister of internal affairs who adopts the interim decision"
    why := "the law gives no criteria for when urgent action is necessary" }

/-- 81/14 čl. 6 st. 2: 'Ako je potrebno hitno postupiti radi sprečavanja nastanka neotklonjivih štetnih posljedica'. -/
def urgentFederal : OpenTerm Dispute :=
  { term := "potrebno hitno postupiti radi sprečavanja nastanka neotklonjivih štetnih posljedica", source := fbihSource
    decidedBy := "the federal minister of internal affairs who adopts the interim decision"
    why := "the law gives no criteria for urgency or for irreparable harm" }

/-- ŽZH čl. 9 (quoted above).

Conditions encoded: a conflict of competence between the two ministries, over any task; urgent action necessary (open term);
the Government of the Federation has not decided; the cantonal minister has adopted a decision. Conduct: the ministry the ŽZH
Ministry treats as the one to perform the task in the meantime. Compliant: the one the cantonal minister's decision names. -/
def cantonalInterim : Norm Dispute Ministry :=
  { source := zzhSource
    enacted := 20040108
    scope := fun s => s.conflict = true ∧ urgentCantonal.Holds s ∧ s.governmentDecided = false ∧
      s.cantonalMinister.isSome = true
    deontic := .duty fun s c => s.cantonalMinister = some c }

/-- 81/14 čl. 6 st. 2 with st. 1 (quoted above).

Conditions encoded: a conflict of competence between the two ministries over a task of čl. 3 st. 2 and 3; urgent action
needed to prevent irreparable harm (open term); the Constitutional Court has not decided; the federal minister has adopted a
decision. Compliant: performing by the ministry the federal minister's decision names. The entry into force is not given
(`enacted`): the two laws are of different legal orders, which no date orders. -/
def federalInterim : Norm Dispute Ministry :=
  { source := fbihSource
    scope := fun s => s.conflict = true ∧ s.sharedTask = true ∧ urgentFederal.Holds s ∧ s.courtDecided = false ∧
      s.federalMinister.isSome = true
    deontic := .duty fun s c => s.federalMinister = some c }

/-- Whenever both articles govern and the two decisions differ, they collide. -/
theorem collide_of (s : Dispute) (hc : cantonalInterim.scope s) (hf : federalInterim.scope s)
    (hne : s.cantonalMinister ≠ s.federalMinister) : Collide cantonalInterim federalInterim s :=
  ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hf,
    fun _ ⟨h1, h2⟩ => hne (h1.trans h2.symm)⟩

/-- Witness: supervision of the transport of dangerous substances, each minister keeping it for their own ministry. -/
def witness : Dispute :=
  { conflict := true, sharedTask := true, governmentDecided := false, courtDecided := false,
    cantonalMinister := some .cantonal, federalMinister := some .federal }

/-- The witness in words: the ŽZH Ministry and the Federal Ministry both claim the supervision of a transport of dangerous
substances, a shared task (81/14 čl. 3 st. 2) that the cantonal law also lists (čl. 10). Both ministers find that urgent action
is needed, the federal one to prevent irreparable harm. The cantonal minister decides that the ŽZH Ministry does it, the
federal minister that the Federal Ministry does. Neither the Government of the Federation nor the Constitutional Court has
decided. ŽZH čl. 9 has the first decision applied, 81/14 čl. 6 st. 2 the second. The norms are of two legal orders and neither
yields, so no reconciling rule decides. -/
theorem conflict (h : Determined [urgentCantonal, urgentFederal] witness) :
    GenuineConflict cantonalInterim federalInterim :=
  ⟨witness,
    collide_of witness ⟨rfl, h _ (by simp), rfl, rfl⟩ ⟨rfl, rfl, h _ (by simp), rfl, rfl⟩ (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the two ministers decide alike, one conduct honours both laws. -/
theorem no_collision_same (s : Dispute) (h : s.cantonalMinister = s.federalMinister) :
    ¬ Collide cantonalInterim federalInterim s := by
  intro ⟨⟨⟨_, _, _, hs⟩, _⟩, _, hcl⟩
  obtain ⟨m, hm⟩ := Option.isSome_iff_exists.mp hs
  exact hcl m ⟨hm, h.symm.trans hm⟩

/-- Control: outside the shared tasks the federal article does not govern, and nothing collides. -/
theorem no_collision_not_shared (s : Dispute) (h : s.sharedTask = false) :
    ¬ Collide cantonalInterim federalInterim s := by
  intro ⟨_, ⟨⟨_, hs, _⟩, _⟩, _⟩
  rw [h] at hs
  exact Bool.noConfusion hs

end BihLaw.Findings.Bih0803
