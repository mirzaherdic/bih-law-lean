import BihLaw.Findings.Bih3377

/-!
# BIH-3378: an assembly notified late must be banned (KS Zakon o javnom okupljanju čl. 16 st. 1 tač. c) vs only limits necessary in a democratic society (European Convention čl. 11, Covenant čl. 21)

Formalized in MH-2377. The treaty norms, their open terms and the reading that a fixed line is enough are in `BihLaw/Findings/Bih3377.lean`. `lateNoticeBan` is used by BIH-3380 and BIH-3331 too.

**The cantonal law** (Službene novine Kantona Sarajevo 32/09, 11/11):
* čl. 16 st. 1: 'Nadležni policijski organ rješenjem će zabraniti održavanje mirnog okupljanja ako: … c) nije blagovremeno i uredno prijavljeno, kada je prijavljivanje obavezno'. Danger is a separate ground (tač. f). St. 2: the ban must be made 'najkasnije 48 sati …
  prije prijavljenog početka' (24 hours in the case of čl. 10 st. 4).
* čl. 10 st. 2: the notice is due 'najkasnije pet dana prije početka održavanja mirnog okupljanja' (120 hours). St. 4: 'Izuzetno …, iz naročito opravdanih razloga, prijava se može podnijeti najkasnije 48 sati prije početka …, uz obrazloženje neprijavljivanja u roku'.
* čl. 11 st. 5: an incomplete notice may be completed. Nothing cures a late one.
* čl. 12: indoor meetings of registered bodies, election rallies and protests of individuals are not notified; čl. 8 st. 2 and 14: spontaneous assemblies on the places set aside for them.
* čl. 23 tač. e lets the police ('ovlašćeni su') stop an assembly not notified in time. That is a power with room for the test. The ban of čl. 16 has none.

**Čl. 5 st. 1**: 'Samo ovim Zakonom mogu se propisati ograničenja slobode javnog okupljanja koja su nužna u demokratskom društvu …'. It says which act may lay limits down and that those of this law are held to be necessary; it does not tell the police to ask
in each case, and čl. 16 st. 1 names no such condition. Read as a condition of every ban, it would remove the collision (`no_collision_if_art5_is_a_condition`).

**The witness** is a notice four days before, without reasons given. It is weaker than that of BIH-3377: the organiser could have been in time, and the European Court accepts sanctions for breaches of the rules on notice (Guide on Article 11, § 102). For the
hypothesis speaks that a ban is not a sanction but the loss of the assembly, that the police have as much time as in a case of čl. 10 st. 4 and more, and that enforcement of these rules 'cannot become an end in itself' (§ 104).
-/

namespace BihLaw.Findings.Bih3378

open BihLaw BihLaw.Findings.Bih3377

/-- 'Naročito opravdani razlozi' for a notice after the ordinary time. No theorem here supposes anything about it: the witnesses give no reasons, or come after the exceptional time too. -/
def justified (source : Source) : OpenTerm Gathering :=
  { term := "naročito opravdani razlozi", source, decidedBy := "the police, under appeal and court review", why := "the law gives no criteria" }

/-- A notice given `n` hours before the start is in time: at least `ordinary` hours, or at least `short` hours with specially justified reasons that it explains. -/
def InTime (source : Source) (ordinary short n : Nat) (s : Gathering) : Prop :=
  ordinary ≤ n ∨ (short ≤ n ∧ s.explained = true ∧ (justified source).Holds s)

/-- The ban for a notice that is not 'blagovremeno i uredno'. Conditions: notice is obligatory; a notice was given; it came early enough for a ban to be made in time (48 hours before the start); it is late or not in due form.
Compliant: the police ban the assembly. -/
def lateNoticeBan (source : Source) (ordinary short : Nat) : Norm Gathering Stopped :=
  { source
    scope := fun s => s.exempt = false ∧ ∃ n, s.notice = some n ∧ 48 ≤ n ∧ ¬ (InTime source ordinary short n s ∧ s.complete = true)
    deontic := .duty fun _ c => c = true }

/-- A small peaceful assembly in a square, with a complete notice `n` hours before that gives no reasons for the delay; no danger. -/
def lateWitness (n : Nat) (immediate : Bool) : Gathering :=
  { peaceful := true, exempt := false, notice := some n, complete := true, explained := false, contraryToNotice := false, danger := false, immediate }

theorem ban_applies (source : Source) {ordinary short n : Nat} {i : Bool} (h48 : 48 ≤ n) (hn : n < ordinary) :
    (lateNoticeBan source ordinary short).applies (lateWitness n i) := by
  refine Norm.applies_of_no_exceptions rfl ⟨rfl, n, rfl, h48, ?_⟩
  intro ⟨ht, _⟩
  rcases ht with ht | ht
  · exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hn ht)
  · exact Bool.noConfusion ht.2.1

/-- One proof for every canton with this rule. -/
theorem conflict_of (name : String) (source : Source) (hj : source.jurisdiction = .canton name) {ordinary short n : Nat} {i : Bool} (h48 : 48 ≤ n) (hn : n < ordinary)
    (h : ¬ necessary.Holds (lateWitness n i)) : GenuineConflict (lateNoticeBan source ordinary short) freedom :=
  ⟨lateWitness n i, ⟨ban_applies source h48 hn, freedom_applies rfl h, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (fun hs => Jurisdiction.noConfusion (hj.symm.trans hs)) (fun hy => hy) (fun hy => hy)⟩

theorem conflict_covenant_of (name : String) (source : Source) (hj : source.jurisdiction = .canton name) {ordinary short n : Nat} {i : Bool} (h48 : 48 ≤ n) (hn : n < ordinary)
    (h : ¬ necessaryCovenant.Holds (lateWitness n i)) : GenuineConflict (lateNoticeBan source ordinary short) freedomCovenant :=
  ⟨lateWitness n i, ⟨ban_applies source h48 hn, freedomCovenant_applies rfl h, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (fun hs => Jurisdiction.noConfusion (hj.symm.trans hs)) (fun hy => hy) (fun hy => hy)⟩

def ksSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službene novine Kantona Sarajevo 32/09, 11/11", article := "čl. 16 st. 1 tač. c, čl. 10 st. 2 i 4" }

/-- Čl. 16 st. 1 tač. c with čl. 10 st. 2 (five days) and st. 4 (48 hours). -/
def ban : Norm Gathering Stopped := lateNoticeBan ksSource 120 48

/-- The witness in words: the organiser of a small standing protest in a square in Sarajevo sends a complete notice 96 hours before the start and gives no reasons for the delay. Nobody is in danger and the police have two days to decide. Čl. 16 st. 1 tač. c has
them ban it. If the ban is not necessary in a democratic society in this case, čl. 11 of the Convention forbids it. -/
theorem conflict (h : ¬ necessary.Holds (lateWitness 96 false)) : GenuineConflict ban freedom :=
  conflict_of "Sarajevo" ksSource rfl (by decide) (by decide) h

/-- The same against the Covenant. -/
theorem conflict_covenant (h : ¬ necessaryCovenant.Holds (lateWitness 96 false)) : GenuineConflict ban freedomCovenant :=
  conflict_covenant_of "Sarajevo" ksSource rfl (by decide) (by decide) h

/-- The Convention is the norm to apply; that does not cure the ban. -/
theorem convention_superior (source : Source) (hr : source.rank = .law) (o k : Nat) : PrevailsBy .superior freedom (lateNoticeBan source o k) :=
  ⟨Or.inr (Or.inr fun h => Rank.noConfusion (hr.symm.trans h)), fun h => h⟩

/-! ## Controls (for a necessary ban and for the fixed line: `Bih3377.no_collision_if_necessary`, `no_collision_if_line_suffices`) -/

/-- Nothing collides where the notice is complete and in time: the pair is about late or defective notices. -/
theorem no_collision_if_in_time (source : Source) (o k n : Nat) (s : Gathering) (hn : s.notice = some n) (ho : o ≤ n) (hc : s.complete = true) :
    ¬ Collide (lateNoticeBan source o k) freedom s := by
  intro h
  obtain ⟨_, m, hm, _, hl⟩ := h.1.1
  have e : n = m := Option.some.inj (hn.symm.trans hm)
  subst e
  exact hl ⟨Or.inl ho, hc⟩

/-- Nor where the exceptional time was kept for specially justified reasons that the notice explains. -/
theorem no_collision_if_justified (source : Source) (o k n : Nat) (s : Gathering) (hn : s.notice = some n) (hk : k ≤ n) (hc : s.complete = true)
    (he : s.explained = true) (hj : (justified source).Holds s) : ¬ Collide (lateNoticeBan source o k) freedom s := by
  intro h
  obtain ⟨_, m, hm, _, hl⟩ := h.1.1
  have e : n = m := Option.some.inj (hn.symm.trans hm)
  subst e
  exact hl ⟨Or.inr ⟨hk, he, hj⟩, hc⟩

/-- Nor where no notice is due. -/
theorem no_collision_if_exempt (source : Source) (o k : Nat) (s : Gathering) (h : s.exempt = true) : ¬ Collide (lateNoticeBan source o k) freedom s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.1)

/-- The reading not taken: čl. 5 st. 1 makes necessity a condition of every single ban. -/
def banIfNecessary (source : Source) (o k : Nat) : Norm Gathering Stopped :=
  { lateNoticeBan source o k with scope := fun s => (lateNoticeBan source o k).scope s ∧ necessary.Holds s }

theorem no_collision_if_art5_is_a_condition (source : Source) (o k : Nat) (s : Gathering) : ¬ Collide (banIfNecessary source o k) freedom s :=
  fun hc => no_collision_if_necessary _ s hc.1.1.2 hc

end BihLaw.Findings.Bih3378
