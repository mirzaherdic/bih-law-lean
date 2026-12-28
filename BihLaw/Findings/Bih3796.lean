import BihLaw.Findings.Bih3378

/-!
# BIH-3796: a peaceful assembly reported late must be banned (RS Zakon o javnom okupljanju čl. 13 st. 1 tač. b) vs only limits necessary in a democratic society (European Convention čl. 11, Covenant čl. 21)

Formalized in MH-2658. The treaty norms and their open terms are in `BihLaw/Findings/Bih3377.lean`, the time of notice (`InTime`) in `BihLaw/Findings/Bih3378.lean`, the same rule in Kanton Sarajevo.

**The law** (Službeni glasnik Republike Srpske 118/08):
* čl. 13 st. 1: 'Nadležni organ će rješenjem zabraniti održavanje mirnog okupljanja, ako: … b) nije blagovremeno i uredno prijavljen'. The grounds are a list, one is enough: danger (tač. d) and health (tač. đ) are separate ones.
* čl. 13 st. 2: the ban 'mora se donijeti najkasnije 24 sata prije prijavljenog početka'. A report that comes later is left out here (BIH-3801 is about it).
* čl. 9 st. 2: the report is due 'najkasnije pet dana prije početka' (120 hours). St. 4: 'Izuzetno …, iz naročito opravdanih razloga, prijava se može podnijeti najkasnije 48 sati prije početka …, uz obrazloženje neprijavljivanja u roku'.
* čl. 11: meetings of registered parties, unions and associations in closed rooms are not reported. The law has no rule on spontaneous assemblies and none on completing or curing a report.
* čl. 21 tač. d lets officers ('ovlašćena su') stop an assembly that is not reported or is banned: a power, with room for a test. The ban of čl. 13 has none.
* čl. 5: 'Samo ovim zakonom mogu se propisati ograničenja prava na javno okupljanje radi zaštite …'. It says which act may lay limits down and for what aims; it does not speak of necessity and gives the police no test. Read as a condition of every ban it would
  remove the collision (`no_collision_if_art5_is_a_condition`).
-/

namespace BihLaw.Findings.Bih3796

open BihLaw BihLaw.Findings.Bih3377 BihLaw.Findings.Bih3378

def rsSource : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službeni glasnik Republike Srpske 118/08", article := "čl. 13 st. 1 tač. b i st. 2, čl. 9 st. 2 i 4" }

/-- Čl. 13 st. 1 tač. b (quoted above). Conditions: a report is due (čl. 9 st. 1, 11); it was made at least 24 hours before the start, so that a ban can still be made (st. 2); it is not both in time and in due form.
Compliant: the police ban the assembly. -/
def ban : Norm Gathering Stopped :=
  { source := rsSource
    scope := fun s => s.exempt = false ∧ ∃ n, s.notice = some n ∧ 24 ≤ n ∧ ¬ (InTime rsSource 120 48 n s ∧ s.complete = true)
    deontic := .duty fun _ c => c = true }

/-- A complete report between 24 and 120 hours before the start that gives no reasons for the delay falls under the ban. -/
theorem late_applies {n : Nat} {i : Bool} (h24 : 24 ≤ n) (hn : n < 120) : ban.applies (lateWitness n i) := by
  refine Norm.applies_of_no_exceptions rfl ⟨rfl, n, rfl, h24, ?_⟩
  intro ⟨ht, _⟩
  rcases ht with ht | ht
  · exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hn ht)
  · exact Bool.noConfusion ht.2.1

/-- For every such report, not the witness alone. -/
theorem conflict_any {n : Nat} {i : Bool} (h24 : 24 ≤ n) (hn : n < 120) (h : ¬ necessary.Holds (lateWitness n i)) : GenuineConflict ban freedom :=
  ⟨lateWitness n i, ⟨late_applies h24 hn, freedom_applies rfl h, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The witness in words: thirty people report a silent protest on a square four days (96 hours) before it, in due form, and give no reasons for the delay. Nobody is in danger and the police have three days to decide and to prepare. Čl. 13 st. 1 tač. b has
them ban it. If the ban is not necessary in a democratic society in this case, čl. 11 of the Convention forbids it. -/
theorem conflict (h : ¬ necessary.Holds (lateWitness 96 false)) : GenuineConflict ban freedom :=
  conflict_any (by decide) (by decide) h

/-- The same against the Covenant. -/
theorem conflict_covenant (h : ¬ necessaryCovenant.Holds (lateWitness 96 false)) : GenuineConflict ban freedomCovenant :=
  ⟨lateWitness 96 false, ⟨late_applies (by decide) (by decide), freedomCovenant_applies rfl h, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- A protest that answers an event and is reported 30 hours before: a stronger case for the hypothesis. The law has no rule for it. -/
theorem conflict_immediate (h : ¬ necessary.Holds (lateWitness 30 true)) : GenuineConflict ban freedom :=
  conflict_any (by decide) (by decide) h

/-- The Convention is the norm to apply; that does not cure the ban. -/
theorem convention_superior : PrevailsBy .superior freedom ban :=
  ⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩

/-! ## Controls -/

/-- If the ban is necessary in the case, nothing collides. -/
theorem no_collision_if_necessary (s : Gathering) (h : necessary.Holds s) : ¬ Collide ban freedom s :=
  Bih3377.no_collision_if_necessary ban s h

/-- Nor if a clear line drawn by the legislator were enough by itself. -/
theorem no_collision_if_line_suffices (s : Gathering) : ¬ Collide ban freedomIfLineSuffices s :=
  Bih3377.no_collision_if_line_suffices ban s

/-- Nor where the report is complete and five days early. -/
theorem no_collision_if_in_time (s : Gathering) (n : Nat) (hn : s.notice = some n) (h : 120 ≤ n) (hc : s.complete = true) : ¬ Collide ban freedom s := by
  intro hk
  obtain ⟨_, m, hm, _, hl⟩ := hk.1.1
  have e : n = m := Option.some.inj (hn.symm.trans hm)
  subst e
  exact hl ⟨Or.inl h, hc⟩

/-- The order does not depend on danger, nor on whether the event could wait. -/
theorem ban_whatever_the_danger (s : Gathering) (d i : Bool) (h : s.explained = false) : ban.scope s ↔ ban.scope { s with danger := d, immediate := i } := by
  simp [ban, InTime, h]

/-- The reading not taken: every single ban needs the test of necessity. -/
def banIfNecessary : Norm Gathering Stopped := { ban with scope := fun s => ban.scope s ∧ necessary.Holds s }

theorem no_collision_if_art5_is_a_condition (s : Gathering) : ¬ Collide banIfNecessary freedom s :=
  fun hc => Bih3377.no_collision_if_necessary _ s hc.1.1.2 hc

end BihLaw.Findings.Bih3796
