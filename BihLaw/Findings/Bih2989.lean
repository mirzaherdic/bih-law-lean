import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2989: an old misdemeanour whose fine the new law has lowered: the law of 2007 still applies (Kanton 10 Zakon o javnom redu i miru čl. 47) vs the milder later law (European Convention čl. 7 st. 1, Covenant čl. 15 st. 1)

Formalized in MH-2072. `conflict` is against the Convention, `conflict_covenant` against the Covenant.

**The cantonal law** (6/23, 7/23; in force 2 August 2023), čl. 47: 'Na prekršaje počinjene prije stupanja na snagu ovog Zakona primijenit će se odredbe Zakona o javnom redu i miru (“Narodne novine Hercegbosanske
županije”, broj 4/07).' No exception for a new law that is milder.

**The fines.** Letting premises for prostitution: 4/07 čl. 9 st. 2, 'Pravna ili fizička osoba … od 1.000,00 do 2.000,00 KM', st. 3, the responsible person 600 to 1.000 KM; 6/23 čl. 32 st. 2, 'Tko …' 200 to 800 KM, st. 3, a
legal person or a craftsman 2.000 to 5.000 KM, st. 4, the responsible person 500 to 1.000 KM. Fireworks without notice or permit: 4/07 čl. 26, 'Pravna ili fizička osoba' 500 to 700 KM; 6/23 čl. 25, only if the show 'izazove
uznemirenost i dovede u pitanje sigurnost građana', 200 to 400 KM, a legal person or craftsman 500 to 800 KM, the responsible person 300 to 600 KM.

**The Convention**, čl. 7 st. 1: 'izrečena kazna neće biti teža od one koja se primjenjivala u vrijeme izvršenja krivičnog djela.' The milder-law rule is not printed. The European Court of Human Rights reads it into the paragraph:
where the law in force at the time of the offence and later laws 'enacted before a final judgment is rendered' differ, 'the courts must apply the law whose provisions are most favourable to the defendant' (Scoppola v. Italy (No. 2)
[GC], 10249/03, § 109).
**The Covenant**, čl. 15 st. 1, third sentence: 'Ako poslije izvršenja ovog krivičnog djela zakon predviđa lakšu kaznu, krivac treba da se koristi time.'

**Whether 'krivično djelo' covers a misdemeanour.** Encoded by the test of the case law, not by the name: a rule for everyone, not for a group with a special status, whose sanction punishes and deters.
* Convention: 'criminal offence' in čl. 7 has an autonomous meaning, assessed by the three criteria of Engel, as in čl. 6 (the Court's Guide on Article 7, § 6). They are applied in Muslija v. Bosnia and Herzegovina (32042/11), §§ 24–31, on a cantonal public order law of the Federation and a fine of 150 KM (under Article 4 of Protocol 7; that law also had up to sixty days of prison, § 29, but the Court
  says that the nature of the offence is enough, § 30). The Guide also lists administrative fines among the penalties of that article (Valico S.r.l. v. Italy; Georgouleas and Nestoras v. Greece, §§ 33–43).
* Covenant: General Comment 32, § 15, extends 'criminal charge' to acts 'criminal in nature with sanctions that, regardless of their qualification in domestic law, must be regarded as penal because of their purpose, character or
  severity'. It speaks of čl. 14; that čl. 15 uses the word in the same sense is an inference, and no decision of the Committee on it was found.
If neither article reached misdemeanours, nothing would collide (`no_collision_if_only_crimes`).

**Whom the treaties bind.** The Convention applies directly and has priority over all other law (Ustav BiH čl. II st. 2), and 'svi sudovi' apply it (st. 6): it speaks to the court that imposes the fine. The Covenant is part of the
Federation's legislation (Ustav Federacije BiH čl. VII.3). If the Covenant bound only the state, it would ask nothing of the fine (`no_collision_if_covenant_binds_only_state`); `conflict` does not depend on that.

**The misdemeanour law** (FBiH Zakon o prekršajima 63/14, 19/25). It has no rule on the milder law; its čl. 18 does not list čl. 5 of the Krivični zakon. Its ways below a minimum are in the model: čl. 19 (mitigation: 'propisana
kazna može se ublažiti … ali ne ispod najmanje zakonske mjere te vrste kazne', the amounts of čl. 22 st. 4) and čl. 27 (a reprimand, 'ukor', for an evidently light case with much reduced responsibility). A conditional sentence
(čl. 25) also fixes a fine, so it is no way out. Čl. 20 lets the court end the case where the offender has undone the harm, but only where the highest fine is 1.000 KM. The halving on payment in time (čl. 23 st. 2) changes what is paid, not what is imposed. Limitation: two years, with interruptions four at most (čl. 50 tač. 1, 52 st. 3).

**Priority.** Canton against state law: nothing reconciles. The Convention is the norm to apply (`convention_superior`); čl. 47 stays in the law and orders the opposite.
-/

namespace BihLaw.Findings.Bih2989

/-- Who committed the misdemeanour. -/
inductive Offender where
  /-- a private person -/
  | person
  /-- 'osoba koja obavlja samostalnu poslovnu djelatnost-obrt'; under 4/07 a 'fizička osoba' -/
  | craftsman
  | legalPerson
  /-- 'odgovorna osoba u pravnoj osobi' -/
  | responsible
  deriving Repr, DecidableEq

/-- What was done. -/
inductive Deed where
  /-- let or gave premises for prostitution -/
  | premises
  /-- held fireworks without notice or permit; `disturbed`: it caused disturbance and endangered the safety of citizens -/
  | fireworks (disturbed : Bool)
  deriving Repr, DecidableEq

/-- A range of fines, in KM, both ends included. -/
structure Range where
  lo : Nat
  hi : Nat
  deriving Repr, DecidableEq

/-- The fine under the law of 2007 (čl. 9 st. 2, 3; čl. 26); `none`: that act is not punished. -/
def oldFine : Deed → Offender → Option Range
  | .premises, .responsible => some ⟨600, 1000⟩
  | .premises, _ => some ⟨1000, 2000⟩
  | .fireworks _, .responsible => none
  | .fireworks _, _ => some ⟨500, 700⟩

/-- The fine under the law of 2023 (čl. 32 st. 2 to 4; čl. 25). -/
def newFine : Deed → Offender → Option Range
  | .premises, .person => some ⟨200, 800⟩
  | .premises, .responsible => some ⟨500, 1000⟩
  | .premises, _ => some ⟨2000, 5000⟩
  | .fireworks false, _ => none
  | .fireworks true, .person => some ⟨200, 400⟩
  | .fireworks true, .responsible => some ⟨300, 600⟩
  | .fireworks true, _ => some ⟨500, 800⟩

/-- The least fine there is (FBiH Zakon o prekršajima čl. 22 st. 4). -/
def leastFine : Offender → Nat
  | .person => 30
  | .responsible => 50
  | .legalPerson => 500
  | .craftsman => 100

/-- A misdemeanour in Kanton 10 on which a court now decides: guilt is established, no decision is final yet and limitation has not run. -/
structure Case where
  deed : Deed
  offender : Offender
  /-- day of the act, `YYYYMMDD` -/
  committed : Nat
  /-- day of the decision, `YYYYMMDD` -/
  decided : Nat
  /-- the conditions of čl. 19 are met: no graver consequences, and mitigating circumstances -/
  mitigating : Bool
  /-- the conditions of čl. 27 are met: an evidently light case with much reduced responsibility -/
  evidentlyLight : Bool
  /-- the rule broken is addressed to everyone, not to a group with a special status -/
  addressedToAll : Bool
  /-- the sanction is meant to punish and deter, not to make good a loss -/
  punitive : Bool
  deriving Repr

/-- Conduct: the sanction the court imposes. -/
inductive Sanction where
  /-- a fine in KM, also one determined in a conditional sentence -/
  | fine (km : Nat)
  /-- 'ukor' -/
  | reprimand
  deriving Repr, DecidableEq

/-- The sanction is one that a law with the range `r` gives in this case, with čl. 19 and 27 of the misdemeanour law. -/
def Range.allows (r : Range) (s : Case) : Sanction → Prop
  | .fine n => n ≤ r.hi ∧ (r.lo ≤ n ∨ (s.mitigating = true ∧ leastFine s.offender ≤ n))
  | .reprimand => s.evidentlyLight = true

/-- `n` is milder than `o`: lower at one end and not higher at the other. Other comparisons are left open. -/
def Milder (n o : Range) : Prop := n.lo ≤ o.lo ∧ n.hi ≤ o.hi ∧ (n.lo < o.lo ∨ n.hi < o.hi)

/-- The day the law of 2023 entered into force: the eighth day after 25 July 2023 (čl. 49). -/
def newLaw : Nat := 20230802

/-- Both laws punish the act, the later one more mildly. -/
def LaterMilder (s : Case) : Prop :=
  s.committed < newLaw ∧ newLaw ≤ s.decided ∧
    ∃ n o, newFine s.deed s.offender = some n ∧ oldFine s.deed s.offender = some o ∧ Milder n o

/-- Criminal by its nature, whatever domestic law calls it (Muslija, §§ 26–31; General Comment 32, § 15). -/
def CriminalByNature (s : Case) : Prop := s.addressedToAll = true ∧ s.punitive = true

def cantonSource : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Hercegbosanske županije 6/23, 7/23", article := "čl. 47" }

def conventionSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article := "čl. 7 st. 1" }

def covenantSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima",
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (text read: UN Mission in Kosovo, Bosnian translation)", article := "čl. 15 st. 1" }

/-- Čl. 47, quoted above, with 4/07 čl. 9 and 26. Conditions: the misdemeanour was committed before the new law entered into force, the case is decided under the new law, and the old law punishes the act.
Compliant: a sanction the law of 2007 gives. -/
def oldLawRule : Norm Case Sanction :=
  { source := cantonSource
    enacted := newLaw
    scope := fun s => s.committed < newLaw ∧ newLaw ≤ s.decided ∧ (oldFine s.deed s.offender).isSome = true
    deontic := .duty fun s c => ∀ o, oldFine s.deed s.offender = some o → o.allows s c }

/-- Convention čl. 7 st. 1, quoted above, as read in Scoppola (No. 2), § 109. Conditions: the act is criminal by its nature, and a law in force before the final judgment punishes it more mildly.
Compliant: a sanction that the milder law gives. Priority over all other law: Ustav BiH čl. II st. 2, 'Ovi akti imaju prioritet nad svim ostalim zakonima.' -/
def convention : Norm Case Sanction :=
  { source := conventionSource
    scope := fun s => CriminalByNature s ∧ LaterMilder s
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun s c => ∀ n, newFine s.deed s.offender = some n → n.allows s c }

/-- Covenant čl. 15 st. 1, third sentence, quoted above. The same conditions; the offender has the benefit of the lighter penalty. No clause giving it priority over a canton's law is used. -/
def covenant : Norm Case Sanction :=
  { source := covenantSource
    scope := fun s => CriminalByNature s ∧ LaterMilder s
    deontic := .duty fun s c => ∀ n, newFine s.deed s.offender = some n → n.allows s c }

/-- A private person let a flat for prostitution on 1 July 2023; the court decides on 1 February 2024. -/
def witness : Case :=
  { deed := .premises, offender := .person, committed := 20230701, decided := 20240201, mitigating := false, evidentlyLight := false, addressedToAll := true, punitive := true }

/-- A private person held unannounced fireworks that disturbed and endangered people, on the same dates. -/
def witnessFireworks : Case := { witness with deed := .fireworks true }

/-- Without mitigation no sanction lies in two ranges that do not meet. -/
theorem no_common {n o : Range} {s : Case} (hm : s.mitigating = false) (hl : s.evidentlyLight = false) (h : n.hi < o.lo) (c : Sanction) :
    ¬ (o.allows s c ∧ n.allows s c) := by
  intro ⟨ho, hn⟩
  cases c with
  | reprimand => exact Bool.noConfusion (hl.symm.trans ho)
  | fine k =>
    obtain ⟨_, h1 | h1⟩ := ho
    · exact Nat.lt_irrefl _ (Nat.lt_of_le_of_lt (Nat.le_trans h1 hn.1) h)
    · exact Bool.noConfusion (hm.symm.trans h1.1)

theorem later_milder : LaterMilder witness :=
  ⟨by decide, by decide, ⟨200, 800⟩, ⟨1000, 2000⟩, rfl, rfl, by unfold Milder; decide⟩

theorem later_milder_fireworks : LaterMilder witnessFireworks :=
  ⟨by decide, by decide, ⟨200, 400⟩, ⟨500, 700⟩, rfl, rfl, by unfold Milder; decide⟩

theorem old_applies : oldLawRule.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl⟩

/-- The witness in words: a private person let a flat for prostitution in Livno on 1 July 2023. The case comes to decision on 1 February 2024, half a year after the new law; there are no mitigating circumstances. Čl. 47 orders the
court to apply the law of 2007: at least 1.000 KM. The new law punishes the same act with at most 800 KM, and čl. 7 st. 1 of the Convention, as the European Court reads it, orders the court to apply the milder law. No sanction meets
both. The norms stand in different legal orders and neither yields. -/
theorem conflict : GenuineConflict oldLawRule convention :=
  ⟨witness, ⟨old_applies, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, later_milder⟩,
      fun c h => no_common (n := ⟨200, 800⟩) (o := ⟨1000, 2000⟩) rfl rfl (by decide) c ⟨h.1 _ rfl, h.2 _ rfl⟩⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same witness against the Covenant, which prints the rule. -/
theorem conflict_covenant : GenuineConflict oldLawRule covenant :=
  ⟨witness, ⟨old_applies, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, later_milder⟩,
      fun c h => no_common (n := ⟨200, 800⟩) (o := ⟨1000, 2000⟩) rfl rfl (by decide) c ⟨h.1 _ rfl, h.2 _ rfl⟩⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The second pair of fines: fireworks, 500 to 700 KM before, 200 to 400 KM now. -/
theorem collide_fireworks : Collide oldLawRule convention witnessFireworks :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, later_milder_fireworks⟩,
    fun c h => no_common (n := ⟨200, 400⟩) (o := ⟨500, 700⟩) rfl rfl (by decide) c ⟨h.1 _ rfl, h.2 _ rfl⟩⟩

/-- The Convention is the norm to apply (Ustav BiH čl. II st. 2). That does not cure čl. 47. -/
theorem convention_superior : PrevailsBy .superior convention oldLawRule :=
  ⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩

/-! ## Controls -/

/-- With the mitigation of čl. 19 a fine of 800 KM meets both laws. -/
theorem no_collision_if_mitigating : ¬ Collide oldLawRule convention { witness with mitigating := true } := by
  intro h
  refine h.2.2 (.fine 800) ⟨?_, ?_⟩
  · intro o ho
    cases ho
    exact ⟨by decide, Or.inr ⟨rfl, by decide⟩⟩
  · intro n hn
    cases hn
    exact ⟨by decide, Or.inl (by decide)⟩

/-- In an evidently light case a reprimand meets both laws. -/
theorem no_collision_if_evidently_light (s : Case) (h : s.evidentlyLight = true) : ¬ Collide oldLawRule convention s :=
  fun hc => hc.2.2 .reprimand ⟨fun _ _ => h, fun _ _ => h⟩

/-- For the responsible person the ranges meet (600 to 1.000 KM and 500 to 1.000 KM). -/
theorem no_collision_responsible (s : Case) (hd : s.deed = .premises) (ho : s.offender = .responsible) : ¬ Collide oldLawRule convention s := by
  intro h
  refine h.2.2 (.fine 1000) ⟨?_, ?_⟩
  · intro o e
    rw [hd, ho] at e
    cases e
    exact ⟨by decide, Or.inl (by decide)⟩
  · intro n e
    rw [hd, ho] at e
    cases e
    exact ⟨by decide, Or.inl (by decide)⟩

/-- For a legal person that let premises the new law is not milder, so the treaties leave the law of 2007 alone. -/
theorem no_collision_legal_person (s : Case) (hd : s.deed = .premises) (ho : s.offender = .legalPerson) : ¬ Collide oldLawRule convention s := by
  intro h
  obtain ⟨_, _, n, o, hn, ho', hm⟩ := h.2.1.1.2
  rw [hd, ho] at hn ho'
  cases hn
  cases ho'
  exact absurd hm.1 (by decide)

/-- The Convention if its čl. 7 reached only what domestic law calls a criminal offence: no misdemeanour is in its scope. -/
def conventionOnlyCrimes : Norm Case Sanction :=
  { convention with scope := fun _ => False }

theorem no_collision_if_only_crimes (s : Case) : ¬ Collide oldLawRule conventionOnlyCrimes s :=
  fun h => h.2.1.1

/-- The Convention by its printed words alone: no penalty heavier than the one applicable at the time of the act. -/
def conventionAsPrinted : Norm Case Sanction :=
  { convention with
    scope := CriminalByNature
    deontic := .duty fun s c => ∀ o k, oldFine s.deed s.offender = some o → c = .fine k → k ≤ o.hi }

/-- Without the Court's reading nothing collides with the Convention in the witness; the Covenant prints the rule. -/
theorem no_collision_as_printed : ¬ Collide oldLawRule conventionAsPrinted witness := by
  intro h
  refine h.2.2 (.fine 1000) ⟨?_, ?_⟩
  · intro o ho
    cases ho
    exact ⟨by decide, Or.inl (by decide)⟩
  · intro o k ho hk
    cases ho
    cases hk
    decide

/-- The Covenant if it bound only the state as a party: it asks nothing of the fine. -/
def covenantBindsOnlyState : Norm Case Sanction :=
  { covenant with deontic := .duty fun _ _ => True }

theorem no_collision_if_covenant_binds_only_state : ¬ Collide oldLawRule covenantBindsOnlyState witness := by
  intro h
  refine h.2.2 (.fine 1000) ⟨?_, trivial⟩
  intro o ho
  cases ho
  exact ⟨by decide, Or.inl (by decide)⟩

/-- Čl. 47 if a court read the milder-law rule into it, as an exception that the article does not write. -/
def oldLawRuleUnlessMilder : Norm Case Sanction :=
  { oldLawRule with exceptions := [{ source := conventionSource, holds := LaterMilder }] }

theorem no_collision_if_read_in (s : Case) : ¬ Collide oldLawRuleUnlessMilder convention s :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1.2

end BihLaw.Findings.Bih2989
