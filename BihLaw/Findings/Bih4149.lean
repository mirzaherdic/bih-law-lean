import BihLaw.Defeasible

/-!
# BIH-4149: a public event reported late must be banned (Kanton 10, Zakon o javnim priredbama čl. 8 st. 1 tač. a) vs freedom of expression, limited only where necessary in a democratic society (European Convention čl. 10, Covenant čl. 19)

Formalized in MH-3663. The result rests on one open term for each treaty. The treaty norms, `lateReportBan`, its general proof and the controls are used by BIH-4150 to BIH-4153 too. The pattern is that of BIH-3378 (freedom of assembly).

**The cantonal law** (Narodne novine Hercegbosanske županije 5/24):
* čl. 8 st. 1: 'Policijska postaja će rješenjem zabraniti održavanje javne priredbe, ako: a) nije pravodobno i uredno prijavljena'. An order, with no test. Danger (tač. d), place (c), measures not carried out (b) and health (f) are separate grounds.
  St. 2: the ban is made 'najkasnije 24 sata prije početka'.
* čl. 6 st. 2: the report is due 'najkasnije petdana prije početka održavanja' (printed so; 120 hours).
* čl. 4 st. 1: 'Javna priredba je okupljanje osoba radi ostvarivanja prihoda u okviru registrirane djelatnosti koje, s obzirom na očekivani broj sudionika ili karakter održavanja, zahtijeva poduzimanje dodatnih mjera osiguranja.' So every event the law governs
  needs extra security, also where there is no danger in the sense of čl. 8 st. 1 tač. d.
* čl. 2 tač. a: '„javna priredba“ je priredba organizirana u skladu s ovim zakonom'. Read as naming what the law governs, as in BIH-3346 to 3348: otherwise čl. 8 could never ban an event for a late report. The other reading is `no_collision_if_compliance_defines`.
* čl. 2 tač. d defines 'naročito opravdani razlozi' (reasons the organiser could not foresee when organising the event). No article of the law uses the term; the assembly laws use it for a shorter time of notice. It is not read as an exception here
  (`no_collision_if_unforeseen_reasons_excuse`), and the witness has no such reasons.
* čl. 3: what the law does not regulate is left to the FBiH Zakon o upravnom postupku. Its čl. 101 gives a party who missed a time limit 'iz opravdanih razloga' a 'povrat u pređašnje stanje', on a motion, and (st. 3) also for an obvious oversight where
  the submission came at most three days late. Whether that covers a report that only opens the procedure is not said. It is written as an exception of the ban, the reading that is kinder to the cantonal law; the witness made no such motion.
* čl. 14 st. 1 tač. e: an officer 'je ovlašten' to stop an event not reported in time. A power, no part of the finding.

**The Convention** (Bosnian translation of the Council of Europe), čl. 10 st. 1: 'Svako ima pravo na slobodu izražavanja. Ovo pravo uključuje … slobodu primanja i prenošenja informacija i ideja, bez miješanja javne vlasti'; st. 2: it 'može podlijegati takvim
formalnostima, uvjetima, ograničenjima ili sankcijama predviđenim zakonom i koje neophodne u demokratskom društvu u interesu …' (listed aims). The formalities stand under the same test of necessity.
**The Covenant**, čl. 19 st. 2: 'Svako lice ima pravo na slobodu izražavanja; … u usmenom, pismenom, štampanom ili umjetničkom obliku'; st. 3: limits 'moraju … biti izričito određena zakonom, a potrebna su iz razloga' (listed aims).

**Whom they bind.** Ustav BiH čl. II st. 6 has every authority within the entities apply the rights of st. 2, so the Convention tells the police not to stop the performance without need. For the Covenant this is less certain (Aneks I tač. 7), so it has a theorem of
its own.

**What the European Court says** (read in MH-3663; it supports or weakens the hypothesis and does not replace it):
* The production of a play is covered by čl. 10, and so are profit-making companies (Guide on Article 10, 31 August 2026, § 15, citing Ulusoy and Others v. Turkey, 34797/03). So tickets and income do not take the performance out.
* For: Tatár and Fáber v. Hungary (26005/08 and 26160/08, 12. 6. 2012), a violation of čl. 10 where two people were fined for a 'performance' they had not notified. The duty to notify may be justified where the authorities must coordinate; there was no such need, and
  applying it to expressions rather than assemblies 'would create a prior restraint which is incompatible with the free communication of ideas' (§ 40). Prior restraints call for 'the most careful scrutiny' (Unifaun Theatre Productions Limited and
  Others v. Malta, 37326/13, § 80, on a banned play).
* Against: that performance had two people and thirteen minutes, and no crowd that needed measures (§§ 29, 39). A public event by its definition needs extra security, and an event for income is planned, so the organiser could have been in time. No judgment on a
  ticketed performance banned for a late report was found.
* What is left for the hypothesis: the law itself takes 24 hours as enough to carry out extra measures (čl. 7 st. 2) and 48 hours to agree on their cost (čl. 16 st. 2); the witness leaves 96.

**Left out of the situation type**: events not reported at all, radio, television and film companies (Convention čl. 10 st. 1, third sentence), foreigners (čl. 16), abuse of rights (čl. 17), a state of emergency (čl. 15; Covenant čl. 4). 'Drugi oblik okupljanja' of
čl. 6 st. 5 must be reported too, but čl. 8 bans only a 'javna priredba'.
-/

namespace BihLaw.Findings.Bih4149

open BihLaw

/-- A gathering that somebody in a canton organises and reports. -/
structure Event where
  /-- 'radi ostvarivanja prihoda u okviru registrirane djelatnosti' -/
  forIncome : Bool
  /-- 'zahtijeva poduzimanje dodatnih mjera osiguranja' -/
  needsMeasures : Bool
  /-- it imparts ideas or is a work of art performed (a play, a concert, a reading), unlike a fair of goods -/
  expressive : Bool
  /-- how many hours before the start it was reported; `none`: not at all -/
  report : Option Nat
  /-- the report is in due form ('uredno') -/
  complete : Bool
  /-- 'naročito opravdani razlozi': the organiser could not foresee the cause of the delay -/
  unforeseen : Bool
  /-- the police allowed a 'povrat u pređašnje stanje' for the missed time -/
  reinstated : Bool
  /-- a real danger to people, property or public order (the separate ground of the ban) -/
  danger : Bool
  deriving Repr

/-- Whether the police ban the event. -/
abbrev Banned := Bool

/-! ## The treaty norms -/

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

def covenantSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima",
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (text read: UN Mission in Kosovo, Bosnian translation)", article }

/-- `Holds`: banning this event is necessary in a democratic society for an aim of čl. 10 st. 2. -/
def necessary : OpenTerm Event :=
  { term := "neophodne u demokratskom društvu", source := conventionSource "čl. 10 st. 2"
    decidedBy := "the police and the courts, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the article lists the aims and leaves the weighing of the restriction against them to the court" }

/-- The test of the Covenant. -/
def necessaryCovenant : OpenTerm Event :=
  { term := "potrebna su iz razloga", source := covenantSource "čl. 19 st. 3"
    decidedBy := "the police and the courts of BiH; the Human Rights Committee gives its views"
    why := "the article lists the aims and leaves the weighing of the restriction against them to whoever applies it" }

/-- Convention čl. 10 (quoted above). Condition: the event expresses something. Exception: the ban is necessary (st. 2). Compliant: the police do not ban it. Priority over all other law: Ustav BiH čl. II st. 2, 'Ovi akti imaju prioritet nad svim ostalim zakonima.' -/
def freedom : Norm Event Banned :=
  { source := conventionSource "čl. 10"
    scope := fun s => s.expressive = true
    exceptions := [{ source := conventionSource "čl. 10 st. 2", holds := fun s => necessary.Holds s }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun _ c => c = false }

/-- Covenant čl. 19 (quoted above), built alike. The Constitution gives it no priority clause. -/
def freedomCovenant : Norm Event Banned :=
  { source := covenantSource "čl. 19"
    scope := fun s => s.expressive = true
    exceptions := [{ source := covenantSource "čl. 19 st. 3", holds := fun s => necessaryCovenant.Holds s }]
    deontic := .duty fun _ c => c = false }

/-- The reading not taken: a clear line drawn by a law (or a 'formalnost' it sets) is within čl. 10 st. 2 by itself, whatever the case. -/
def freedomIfLineSuffices : Norm Event Banned :=
  { freedom with exceptions := [{ source := conventionSource "čl. 10 st. 2", holds := fun _ => True }] }

theorem freedom_applies {s : Event} (he : s.expressive = true) (h : ¬ necessary.Holds s) : freedom.applies s :=
  ⟨he, fun e hm => by rw [List.mem_singleton.1 hm]; exact h⟩

theorem freedomCovenant_applies {s : Event} (he : s.expressive = true) (h : ¬ necessaryCovenant.Holds s) : freedomCovenant.applies s :=
  ⟨he, fun e hm => by rw [List.mem_singleton.1 hm]; exact h⟩

/-! ## The cantonal norm -/

/-- FBiH Zakon o upravnom postupku čl. 101, applied subsidiarily (quoted above): a report for which the missed time was forgiven counts as timely. -/
def reinstatement : Exception Event :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku", gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 101" }
    holds := fun s => s.reinstated = true ∧ s.complete = true }

/-- The ban for a report that is not 'pravodobno i uredno'. Conditions: a public event (income, registered business, extra security); it was reported early enough for a ban to be made in time (`last` hours before the start); the report is later than `ordinary` hours
before the start, or not in due form. Compliant: the police ban it. -/
def lateReportBan (source : Source) (ordinary last : Nat) : Norm Event Banned :=
  { source
    scope := fun s => s.forIncome = true ∧ s.needsMeasures = true ∧ ∃ n, s.report = some n ∧ last ≤ n ∧ ¬ (ordinary ≤ n ∧ s.complete = true)
    exceptions := [reinstatement]
    deontic := .duty fun _ c => c = true }

/-- An evening of satire with sold tickets, completely reported `n` hours before; enough spectators to need extra security, no danger, no excuse and no motion for reinstatement. -/
def lateWitness (n : Nat) : Event :=
  { forIncome := true, needsMeasures := true, expressive := true, report := some n, complete := true, unforeseen := false, reinstated := false, danger := false }

theorem ban_applies (source : Source) {ordinary last n : Nat} (hl : last ≤ n) (hn : n < ordinary) : (lateReportBan source ordinary last).applies (lateWitness n) := by
  refine ⟨⟨rfl, rfl, n, rfl, hl, fun h => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hn h.1)⟩, ?_⟩
  intro e he
  rw [List.mem_singleton.1 he]
  exact fun h => Bool.noConfusion h.1

/-- One proof for every canton with this rule. -/
theorem conflict_of (name : String) (source : Source) (hj : source.jurisdiction = .canton name) {ordinary last n : Nat} (hl : last ≤ n) (hn : n < ordinary)
    (h : ¬ necessary.Holds (lateWitness n)) : GenuineConflict (lateReportBan source ordinary last) freedom :=
  ⟨lateWitness n, ⟨ban_applies source hl hn, freedom_applies rfl h, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (fun hs => Jurisdiction.noConfusion (hj.symm.trans hs)) (fun hy => hy) (fun hy => hy)⟩

theorem conflict_covenant_of (name : String) (source : Source) (hj : source.jurisdiction = .canton name) {ordinary last n : Nat} (hl : last ≤ n) (hn : n < ordinary)
    (h : ¬ necessaryCovenant.Holds (lateWitness n)) : GenuineConflict (lateReportBan source ordinary last) freedomCovenant :=
  ⟨lateWitness n, ⟨ban_applies source hl hn, freedomCovenant_applies rfl h, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (fun hs => Jurisdiction.noConfusion (hj.symm.trans hs)) (fun hy => hy) (fun hy => hy)⟩

def k10Source : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o javnim priredbama",
    gazette := "Narodne novine Hercegbosanske županije 5/24", article := "čl. 8 st. 1 tač. a i st. 2, čl. 6 st. 2, čl. 4 st. 1" }

/-- Čl. 8 st. 1 tač. a with čl. 6 st. 2 (five days) and čl. 8 st. 2 (24 hours). -/
def ban : Norm Event Banned := lateReportBan k10Source 120 24

/-- The witness in words: a theatre company whose registered business is performing reports an evening of political satire in Livno, with sold tickets, four days (96 hours) before it. The report is complete; the house needs extra security, but nothing suggests a
danger; the company has no excuse for the delay and asks for no reinstatement. Čl. 8 st. 1 tač. a has the police ban it. If the ban is not necessary in a democratic society in this case, čl. 10 of the Convention forbids it. -/
theorem conflict (h : ¬ necessary.Holds (lateWitness 96)) : GenuineConflict ban freedom :=
  conflict_of "10" k10Source rfl (by decide) (by decide) h

/-- The same against the Covenant. -/
theorem conflict_covenant (h : ¬ necessaryCovenant.Holds (lateWitness 96)) : GenuineConflict ban freedomCovenant :=
  conflict_covenant_of "10" k10Source rfl (by decide) (by decide) h

/-- The Convention is the norm to apply; that does not cure the ban. -/
theorem convention_superior (source : Source) (hr : source.rank = .law) (o l : Nat) : PrevailsBy .superior freedom (lateReportBan source o l) :=
  ⟨Or.inr (Or.inr fun h => Rank.noConfusion (hr.symm.trans h)), fun h => h⟩

/-! ## Controls -/

/-- If the ban is necessary in the case, nothing collides, with any norm of any canton. -/
theorem no_collision_if_necessary (n : Norm Event Banned) (s : Event) (h : necessary.Holds s) : ¬ Collide n freedom s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

/-- Nor if a clear line drawn by the legislator were enough by itself. -/
theorem no_collision_if_line_suffices (n : Norm Event Banned) (s : Event) : ¬ Collide n freedomIfLineSuffices s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, trivial⟩

/-- Nor for an event that expresses nothing, such as a fair of goods. -/
theorem no_collision_if_not_expressive (n : Norm Event Banned) (s : Event) (h : s.expressive = false) : ¬ Collide n freedom s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1)

/-- Nor where the report is complete and in time: the pair is about late or defective reports. -/
theorem no_collision_if_in_time (source : Source) (o l n : Nat) (s : Event) (hn : s.report = some n) (ho : o ≤ n) (hc : s.complete = true) :
    ¬ Collide (lateReportBan source o l) freedom s := by
  intro h
  obtain ⟨_, _, m, hm, _, hl⟩ := h.1.1
  have e : n = m := Option.some.inj (hn.symm.trans hm)
  subst e
  exact hl ⟨ho, hc⟩

/-- Nor where the police forgave the missed time (Zakon o upravnom postupku čl. 101). -/
theorem no_collision_if_reinstated (source : Source) (o l : Nat) (s : Event) (hr : s.reinstated = true) (hc : s.complete = true) :
    ¬ Collide (lateReportBan source o l) freedom s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, hr, hc⟩

/-- The reading not taken: the defined but unused 'naročito opravdani razlozi' excuse a late report. -/
def banUnlessUnforeseen (source : Source) (o l : Nat) : Norm Event Banned :=
  { lateReportBan source o l with exceptions := [reinstatement, { source, holds := fun s => s.unforeseen = true }] }

/-- On it nothing collides where there were such reasons. -/
theorem no_collision_if_unforeseen_reasons_excuse (source : Source) (o l : Nat) (s : Event) (h : s.unforeseen = true) : ¬ Collide (banUnlessUnforeseen source o l) freedom s :=
  not_collide_of_defeated_left ⟨_, List.mem_cons_of_mem _ (List.mem_singleton.2 rfl), h⟩

/-- The witness has none, so the ban applies to it on that reading too. -/
theorem ban_applies_on_that_reading (source : Source) {o l n : Nat} (hl : l ≤ n) (hn : n < o) : (banUnlessUnforeseen source o l).applies (lateWitness n) := by
  refine ⟨(ban_applies source hl hn).1, ?_⟩
  intro e he
  rcases List.mem_cons.1 he with rfl | he
  · exact fun h => Bool.noConfusion h.1
  · rw [List.mem_singleton.1 he]
    exact fun h => Bool.noConfusion h

/-- The reading not taken: only an event organised as the law asks, so reported in time and in due form, is a 'javna priredba'. -/
def banIfComplianceDefines (source : Source) (o l : Nat) : Norm Event Banned :=
  { lateReportBan source o l with scope := fun s => (lateReportBan source o l).scope s ∧ ∃ n, s.report = some n ∧ o ≤ n ∧ s.complete = true }

/-- On it the ban for a late report would have no case at all, which speaks against it. -/
theorem no_case_if_compliance_defines (source : Source) (o l : Nat) (s : Event) : ¬ (banIfComplianceDefines source o l).scope s := by
  intro h
  obtain ⟨⟨_, _, m, hm, _, hl⟩, n, hn, ho, hc⟩ := h
  have e : n = m := Option.some.inj (hn.symm.trans hm)
  subst e
  exact hl ⟨ho, hc⟩

theorem no_collision_if_compliance_defines (source : Source) (o l : Nat) (s : Event) : ¬ Collide (banIfComplianceDefines source o l) freedom s :=
  fun hc => no_case_if_compliance_defines source o l s hc.1.1

/-- The order does not depend on danger. -/
theorem ban_whatever_the_danger (source : Source) (o l : Nat) (s : Event) (d : Bool) :
    (lateReportBan source o l).scope s ↔ (lateReportBan source o l).scope { s with danger := d } :=
  Iff.rfl

end BihLaw.Findings.Bih4149
