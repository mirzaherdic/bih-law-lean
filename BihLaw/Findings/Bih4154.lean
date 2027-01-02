import BihLaw.Defeasible

/-!
# BIH-4154: a public event reported late must be banned (USK Zakon o javnim priredbama čl. 9 st. 1 tač. a) vs freedom of expression, limited only where necessary (European Convention čl. 10, Covenant čl. 19)

Formalized in MH-3664. The result rests on one open term for each treaty. The model, the treaty norms and the general proof are used by BIH-4155, 4156 and 4157 too. Twins on the freedom of assembly: BIH-3378, 3380, 3331.

**The cantonal law** (Službeni glasnik Unsko-sanskog kantona 4/24):
* čl. 9 st. 1: 'Nadležna policijska uprava će rješenjem zabraniti održavanje javne priredbe ako: a) nije pravovremeno i uredno prijavljena'. 'Će … zabraniti' is an order. Danger (d), health (f), the place (c) and measures not carried out (b) are
  grounds of their own. St. 2: the ruling is served 'najkasnije 24 sata prije početka'.
* čl. 7 st. 2: the report is due 'najkasnije sedam dana prije početka održavanja' (168 hours). There is no shorter time for special reasons: 'naročito opravdani razlozi' are defined in čl. 2 tač. e and used nowhere.
* čl. 5 st. 1: 'Javna priredba je okupljanje lica radi ostvarivanja prihoda u okviru registrovane djelatnosti koje, s obzirom na očekivan broj učesnika ili karakter održavanja, zahtijeva poduzimanje dodatnih mjera osiguranja.' So an event is one that needs
  extra security; the witness is one too. Čl. 2 tač. a ('priredba organizirana u skladu sa ovim Zakonom') names what the law governs and sets no condition, or čl. 9 could never ban an event (BIH-3346 to 3348).
* čl. 15 st. 1 lets officers prevent only events banned under b) and d). The ban under a) is still an order to the police administration, with a ruling that forbids the event.

**The Convention** (Bosnian translation of the Council of Europe), čl. 10 st. 1: 'Svako ima pravo na slobodu izražavanja. Ovo pravo uključuje … slobodu primanja i prenošenja informacija i ideja, bez miješanja javne vlasti'; st. 2: it may be subject to
'takvim formalnostima, uvjetima, ograničenjima ili sankcijama predviđenim zakonom i koje neophodne u demokratskom društvu u interesu …' (listed aims). The report is a formality; the ban that follows its lateness has to be necessary all the same.
**The Covenant**, čl. 19 st. 2: expression also 'u umjetničkom obliku'; st. 3: limits must be 'izričito određena zakonom, a potrebna su iz razloga' (a) of the rights of others, (b) of state security, public order, health and morals.

**Whom they bind.** Ustav BiH čl. II st. 6: every authority within the entities applies the rights of st. 2, so the Convention tells the police themselves not to stop the event without need. The Covenant stands only in Aneks I (tač. 7); that it binds the police
directly is less certain, so it has a theorem of its own.

**The open term.** Whether this ban is necessary is for the courts, and the theorem supposes that it is not. That the rule is fixed proves nothing by itself: a legislator may draw a clear line (`no_collision_if_line_suffices`). Two judgments were read:
* Ulusoy and Others v. Turkey (34797/03, in French), §§ 42, 44, 53, 54: a play is expression, those who perform it too; prior restraints are not forbidden in themselves but call for the closest scrutiny; the refusal of a hall for a play was not necessary where
  nothing showed a harm. The refusal there rested on alleged danger, not on a time limit.
* Tatár and Fáber v. Hungary (26005/08, 26160/08), §§ 40, 41: a notice may be justified in certain cases, since it lets the authorities coordinate; a fine for a missing notice of an artistic and political performance was a breach, since there was nothing to
  coordinate. An event that needs extra security is another case, which speaks for the line here.
The witness is weak in one more point: an event for income is planned, so the organiser could have been in time.

**Left out of the situation type**: events on roads, which need an approval (čl. 7 st. 4); political activity of foreigners (Convention čl. 16); derogation in an emergency (Convention čl. 15, Covenant čl. 4); abuse of rights (Convention čl. 17, Covenant čl. 5).
-/

namespace BihLaw.Findings.Bih4154

open BihLaw

/-- A gathering held for income, reported to the police of a canton. -/
structure Event where
  /-- 'radi ostvarivanja prihoda u okviru registrovane djelatnosti' -/
  forIncome : Bool
  /-- it needs extra security, by the expected number of people or its character -/
  needsMeasures : Bool
  /-- how many hours before the start the report came -/
  reported : Nat
  /-- the report is in due form ('uredno') -/
  complete : Bool
  /-- it imparts information or ideas, as a play, a concert or a reading does (a fair of goods may not) -/
  expressive : Bool
  /-- a danger to people, property, order or health -/
  danger : Bool
  deriving Repr

/-- Whether the police forbid the event. -/
abbrev Banned := Bool

/-! ## The treaty norms -/

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

def covenantSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima",
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (text read: UN Mission in Kosovo, Bosnian translation)", article }

/-- `Holds`: forbidding this event is necessary in a democratic society for an aim of čl. 10 st. 2. -/
def necessary : OpenTerm Event :=
  { term := "neophodne u demokratskom društvu", source := conventionSource "čl. 10 st. 2"
    decidedBy := "the police and the courts, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the article lists the aims and leaves the weighing of the restriction against them to the court" }

/-- The test of the Covenant. -/
def necessaryCovenant : OpenTerm Event :=
  { term := "potrebna su iz razloga", source := covenantSource "čl. 19 st. 3"
    decidedBy := "the police and the courts of BiH; the Human Rights Committee gives its views"
    why := "the article lists the aims and leaves the weighing of the restriction against them to whoever applies it" }

/-- Convention čl. 10 (quoted above). Condition: the event is an expression. Exception: forbidding it is necessary (st. 2). Compliant: the authority does not forbid it.
Priority over all other law: Ustav BiH čl. II st. 2, 'Ovi akti imaju prioritet nad svim ostalim zakonima.' -/
def freedom : Norm Event Banned :=
  { source := conventionSource "čl. 10"
    scope := fun s => s.expressive = true
    exceptions := [{ source := conventionSource "čl. 10 st. 2", holds := fun s => necessary.Holds s }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun _ c => c = false }

/-- Covenant čl. 19 st. 2 and 3 (quoted above), built alike. The Constitution gives it no priority clause. -/
def freedomCovenant : Norm Event Banned :=
  { source := covenantSource "čl. 19"
    scope := fun s => s.expressive = true
    exceptions := [{ source := covenantSource "čl. 19 st. 3", holds := fun s => necessaryCovenant.Holds s }]
    deontic := .duty fun _ c => c = false }

/-- The reading not taken: a limit that a clear law lays down is within čl. 10 st. 2 by itself, whatever the case. -/
def freedomIfLineSuffices : Norm Event Banned :=
  { freedom with exceptions := [{ source := conventionSource "čl. 10 st. 2", holds := fun _ => True }] }

/-! ## The ban, for the three cantons -/

/-- The ban of an event not reported in time and in due form. Conditions: a gathering for income in a registered activity; where the law's definition asks for it (`measures`), one that needs extra security; the report came while a ban could still be made
(`lastHour` before the start); it came less than seven days (168 hours) before the start or is not in due form. Compliant: the police forbid the event. -/
def lateReportBan (source : Source) (measures : Bool) (lastHour : Nat) : Norm Event Banned :=
  { source
    scope := fun s => s.forIncome = true ∧ (measures = true → s.needsMeasures = true) ∧ lastHour ≤ s.reported ∧ ¬ (168 ≤ s.reported ∧ s.complete = true)
    deontic := .duty fun _ c => c = true }

/-- An evening of political satire with sold tickets, reported in full six days before it. It needs the usual extra security, which the organiser has arranged; nothing suggests a danger. -/
def witness : Event :=
  { forIncome := true, needsMeasures := true, reported := 144, complete := true, expressive := true, danger := false }

theorem ban_applies (source : Source) (m : Bool) {l : Nat} (hl : l ≤ 144) : (lateReportBan source m l).applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, fun _ => rfl, hl, fun h => absurd h.1 (by decide)⟩

theorem freedom_applies (h : ¬ necessary.Holds witness) : freedom.applies witness :=
  ⟨rfl, fun e he => by rw [List.mem_singleton.1 he]; exact h⟩

theorem freedomCovenant_applies (h : ¬ necessaryCovenant.Holds witness) : freedomCovenant.applies witness :=
  ⟨rfl, fun e he => by rw [List.mem_singleton.1 he]; exact h⟩

/-- One proof for every canton with this rule. -/
theorem conflict_of (name : String) (source : Source) (hj : source.jurisdiction = .canton name) (m : Bool) {l : Nat} (hl : l ≤ 144)
    (h : ¬ necessary.Holds witness) : GenuineConflict (lateReportBan source m l) freedom :=
  ⟨witness, ⟨ban_applies source m hl, freedom_applies h, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (fun hs => Jurisdiction.noConfusion (hj.symm.trans hs)) (fun hy => hy) (fun hy => hy)⟩

theorem conflict_covenant_of (name : String) (source : Source) (hj : source.jurisdiction = .canton name) (m : Bool) {l : Nat} (hl : l ≤ 144)
    (h : ¬ necessaryCovenant.Holds witness) : GenuineConflict (lateReportBan source m l) freedomCovenant :=
  ⟨witness, ⟨ban_applies source m hl, freedomCovenant_applies h, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (fun hs => Jurisdiction.noConfusion (hj.symm.trans hs)) (fun hy => hy) (fun hy => hy)⟩

/-! ## Unsko-sanski kanton -/

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o javnim priredbama Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 4/24", article }

/-- Čl. 9 st. 1 tač. a and st. 2 (24 hours), čl. 7 st. 2 (seven days), čl. 5 st. 1 (the definition, with its need for extra security). -/
def ban : Norm Event Banned := lateReportBan (uskSource "čl. 9 st. 1 tač. a, čl. 7 st. 2") true 24

/-- The witness in words: a theatre company whose registered business is performing reports an evening of political satire with sold tickets, in full, six days before it instead of seven. The police have five days to rule. Nothing suggests a danger. Čl. 9 st. 1
tač. a has them forbid it. If that is not necessary in a democratic society in this case, čl. 10 of the Convention forbids them to. The norms are of two legal orders and neither yields. -/
theorem conflict (h : ¬ necessary.Holds witness) : GenuineConflict ban freedom :=
  conflict_of "Unsko-sanski" _ rfl true (by decide) h

/-- The same against the Covenant. -/
theorem conflict_covenant (h : ¬ necessaryCovenant.Holds witness) : GenuineConflict ban freedomCovenant :=
  conflict_covenant_of "Unsko-sanski" _ rfl true (by decide) h

/-- The Convention is the norm to apply; that does not cure the cantonal order. -/
theorem convention_superior (source : Source) (hr : source.rank = .law) (m : Bool) (l : Nat) : PrevailsBy .superior freedom (lateReportBan source m l) :=
  ⟨Or.inr (Or.inr fun h => Rank.noConfusion (hr.symm.trans h)), fun h => h⟩

/-! ## Controls -/

/-- If forbidding the event is necessary in the case, nothing collides, with any norm. -/
theorem no_collision_if_necessary (n : Norm Event Banned) (s : Event) (h : necessary.Holds s) : ¬ Collide n freedom s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

theorem no_collision_covenant_if_necessary (n : Norm Event Banned) (s : Event) (h : necessaryCovenant.Holds s) : ¬ Collide n freedomCovenant s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

/-- Nor if a clear line drawn by the legislator were enough by itself. -/
theorem no_collision_if_line_suffices (n : Norm Event Banned) (s : Event) : ¬ Collide n freedomIfLineSuffices s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, trivial⟩

/-- Nor for an event that expresses nothing. -/
theorem no_collision_if_no_expression (n : Norm Event Banned) (s : Event) (h : s.expressive = false) : ¬ Collide n freedom s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1)

/-- Nor where the report is complete and seven days early: the pair is about late or defective reports. -/
theorem no_collision_if_in_time (source : Source) (m : Bool) (l : Nat) (s : Event) (h : 168 ≤ s.reported) (hc : s.complete = true) :
    ¬ Collide (lateReportBan source m l) freedom s :=
  fun hk => hk.1.1.2.2.2 ⟨h, hc⟩

/-- The ban does not ask for a danger. -/
theorem ban_whatever_the_danger (source : Source) (m : Bool) (l : Nat) (s : Event) (d : Bool) :
    (lateReportBan source m l).scope s ↔ (lateReportBan source m l).scope { s with danger := d } :=
  Iff.rfl

/-- The reading not taken for the laws of Tuzlanski kanton and Kanton Sarajevo: their čl. 5 st. 1 makes necessity a condition of every single ban. The law of Unsko-sanski kanton has no such sentence. -/
def banIfNecessary (source : Source) (m : Bool) (l : Nat) : Norm Event Banned :=
  { lateReportBan source m l with scope := fun s => (lateReportBan source m l).scope s ∧ necessary.Holds s }

theorem no_collision_if_art5_is_a_condition (source : Source) (m : Bool) (l : Nat) (s : Event) : ¬ Collide (banIfNecessary source m l) freedom s :=
  fun hc => no_collision_if_necessary _ s hc.1.1.2 hc

end BihLaw.Findings.Bih4154
