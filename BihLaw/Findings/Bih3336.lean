import BihLaw.Defeasible

/-!
# BIH-3336: court for the dispute over the ban of a peaceful assembly: municipal (Kanton 10 Zakon o mirnom okupljanju čl. 16 st. 5) vs cantonal (FBiH Zakon o upravnim sporovima čl. 5)

Formalized in MH-2366.

* **Kanton 10** ("K10"): Zakon o mirnom okupljanju, Narodne novine Hercegbosanske županije 5/24, in force 17. 7. 2024 (čl. 34). Čl. 15: the police ban an
  assembly by a ruling; čl. 16 st. 1, 2 and 4: the organiser appeals to the minister, who decides; st. 5: 'Protiv rješenja iz stavka 4. ovog članka može se
  pokrenuti upravni spor pred nadležnim općinskim sudom.'
* **Law on administrative disputes** ("ZUS"): Službene novine Federacije BiH 9/05. Čl. 5: 'Upravne sporove rješava kantonalni sud i to prema sjedištu
  prvostepenog organa odnosno njegove organizacione jedinice.' It covers acts of the administration of the Federation and the cantons (čl. 1, 4) that
  decide on a right in an administrative matter (čl. 8), made at second instance (čl. 9 st. 1). Čl. 11 excludes matters with court protection elsewhere or
  excluded by a law, and those decided under constitutional powers by a parliament or the president; none fits, since K10 itself opens an 'upravni spor'.
* **Law on courts** ("ZS"): Zakon o sudovima u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 38/05 to 85/21. Čl. 28 tač. 1 d: the cantonal court
  decides at first instance 'u svim upravnim sporovima'. Čl. 27, on the municipal courts, names none, and ends in tač. 5 h: 'da vrši druge poslove određene
  zakonom'. Čl. 80 st. 2: 'U slučaju da je ovaj Zakon u suprotnosti sa drugim zakonima u Federaciji primjenjivat će se ovaj Zakon.'; st. 3 excepts only special
  competences of the Supreme Court; st. 4: the cantons are to align their laws with it.

**Readings.**
* 'Nadležnim općinskim sudom' is not a mere reference to whichever court is competent: 'nadležnim' says which of the municipal courts, and the kind of court is
  named. If the words only pointed to the competent court, nothing would collide (`no_conflict_if_reference_only`).
* Čl. 27 tač. 5 h of the courts law does not let a canton move the dispute: it gives the municipal courts 'other' work, and administrative disputes, all of them, are
  given to the cantonal courts by the next article. If a cantonal law could use it so, the case would leave both general rules
  (`no_collision_if_other_work`).
* 'Može se pokrenuti' lets the organiser sue or not; where he sues, the sentence names the court. Read as a permission to sue there, it collides too
  (`conflict_as_permission`).

**Unlike BIH-1787 and BIH-1851** (rejected): there a federal law named the Supreme Court, which čl. 29 st. 2 and čl. 80 st. 3 of the courts law allow. Neither
allows it for a cantonal law or a municipal court.

**Priority.** A cantonal law against federal laws: neither the later nor the special rule orders them. Čl. 80 st. 2 names the law to apply; between two legal orders
that is no settled pair but an unlawful lower rule, as with čl. 113 of the misdemeanour law (`docs/method/conflicts.md`).

Modelling choice. Conduct is the kind of court that decides the claim at first instance. Which cantonal or municipal court by territory is outside the question.
-/

namespace BihLaw.Findings.Bih3336

open BihLaw

/-- A claim that starts an administrative dispute in the Federation, against a ruling made at second instance. -/
structure Claim where
  /-- The ruling is one of an administrative body of the Federation, a canton, a town or a municipality, or of an institution with public powers (ZUS čl. 4),
  on a right or duty in an administrative matter (čl. 8), and none of the exclusions of čl. 11 holds. -/
  reviewableAct : Bool
  /-- The ruling is the minister's in Kanton 10 on the organiser's appeal against the ban of a peaceful assembly (K10 čl. 15, 16 st. 4). -/
  k10AssemblyBan : Bool

inductive Court where
  | municipal
  | cantonal
  | supreme
  deriving DecidableEq, Repr

/-- K10 čl. 16 st. 5 (quoted above). Condition: a claim against the minister's ruling on the appeal. -/
def municipalCourt : Norm Claim Court :=
  { source :=
      { jurisdiction := .canton "10", rank := .law, act := "Zakon o mirnom okupljanju",
        gazette := "Narodne novine Hercegbosanske županije 5/24", article := "čl. 16 st. 5" }
    enacted := 20240717
    scope := fun s => s.k10AssemblyBan = true
    deontic := .duty fun _ c => c = .municipal }

/-- ZUS čl. 5 (quoted above), with čl. 1, 4, 8, 9 and 11 on what an administrative dispute is. In force 24. 2. 2005 (čl. 78). -/
def cantonalCourt : Norm Claim Court :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnim sporovima",
        gazette := "Službene novine Federacije BiH 9/05", article := "čl. 5 st. 1" }
    enacted := 20050224
    scope := fun s => s.reviewableAct = true
    deontic := .duty fun _ c => c = .cantonal }

/-- ZS čl. 28 tač. 1 d with čl. 80 st. 2 (quoted above). In force 12. 7. 2005 (čl. 81). -/
def courtsLaw : Norm Claim Court :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o sudovima u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21", article := "čl. 28 tač. 1 podtač. d" }
    enacted := 20050712
    scope := fun s => s.reviewableAct = true
    overrides := fun src => src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n)
    deontic := .duty fun _ c => c = .cantonal }

/-- A police administration in Kanton 10 bans an assembly, the minister rejects the organiser's appeal, and the organiser sues. -/
def witness : Claim := { reviewableAct := true, k10AssemblyBan := true }

/-- The witness in words: the organiser of an assembly banned in Livno sues against the minister's ruling. The ruling is an act of a cantonal administrative body
at second instance, so ZUS čl. 5 gives the dispute to the cantonal court; K10 čl. 16 st. 5 gives it to the municipal court. One court decides. -/
theorem conflict : GenuineConflict municipalCourt cantonalCourt :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun _ h => Court.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same against the courts law. -/
theorem conflict_courts_law : GenuineConflict municipalCourt courtsLaw :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun _ h => Court.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- K10 čl. 16 st. 5 read as a permission to sue before the municipal court collides as well. -/
theorem conflict_as_permission :
    GenuineConflict { municipalCourt with deontic := .permission fun _ c => c = .municipal } cantonalCourt :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, .municipal, rfl, fun h => Court.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The reading not followed: the words only point to the court competent under the federal laws. -/
theorem no_conflict_if_reference_only :
    ¬ GenuineConflict { municipalCourt with deontic := .duty fun s c => s.reviewableAct = true → c = .cantonal } cantonalCourt :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h .cantonal ⟨fun _ => rfl, rfl⟩

/-- The other reading not followed: ZS čl. 27 tač. 5 h lets a cantonal law give the municipal court this dispute, as an exception to the general rule. -/
def otherWork : Exception Claim :=
  { source := { courtsLaw.source with article := "čl. 27 tač. 5 podtač. h" }
    holds := fun s => s.k10AssemblyBan = true }

theorem no_collision_if_other_work (s : Claim) : ¬ Collide municipalCourt { cantonalCourt with exceptions := [otherWork] } s :=
  fun h => h.2.1.2 otherWork (List.Mem.head _) h.1.1

end BihLaw.Findings.Bih3336
