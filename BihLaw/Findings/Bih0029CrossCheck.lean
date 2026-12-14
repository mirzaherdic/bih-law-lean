import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0029, cross-check (MH-267)

Second formalization, written without reading `BihLaw.Findings.Bih0029` or the finding's
explanation (docs/method.md, "Cross-check").

Ustav Federacije Bosne i Hercegovine (Službene novine Federacije BiH 1/94 … 88/08, amendments I–CIX;
the House of Representatives' unofficial consolidated text), with Amendment CXXIII (Službene novine
Federacije BiH 79/22, ispravka 80/22):

* čl. IV.C.4 st. 4 (added by Amendment LVIII, 22/02, changed by Amendment CIII, 20/04, per the
  source's footnote): "Visoko sudsko i tužilačko vijeće Bosne i Hercegovine, kao tijelo na državnom
  nivou, osigurava samostalnost, nezavisnost, nepristrasnost, stručnost i efikasnost sudova i
  tužilačke dužnosti u Federaciji. Nadležnosti Visokog sudskog i tužilačkog vijeća, između ostalog,
  uključuju imenovanje, vođenje disciplinskog postupka protiv i smjenjivanja sudija, osim sudija
  Ustavnog suda Federacije i obuhvataju i tužioce i zamjenike tužioca u Federaciji."
* čl. V.11 st. 2 (Amendment LXII, 22/02): "Sudije kantonalnih sudova, uključujući i predsjednike
  sudova, odabira, imenuje, provodi disciplinski postupak protiv i smjenjuje Visoko sudsko i tužilačko
  vijeće Federacije u skladu sa zakonom."
* čl. VI.7 st. 3 (Amendment LXIII, 22/02): the same for "Sudije općinskih sudova".
* čl. IV.C.6 st. 1 as replaced by Amendment CXXIII (2022): "Sudije Vrhovnog suda, uključujući i
  predsjednika Suda, bira, imenuje, provodi disciplinski postupak protiv i smjenjuje Visoko sudsko i
  tužilačko vijeće Bosne i Hercegovine u skladu sa zakonom." (before: "… Visoko sudsko i tužilačko
  vijeće", as V.11 and VI.7 still read for their courts.) It agrees with IV.C.4 st. 4 and is not part
  of the collision; it shows the 2022 amendment brought only the Supreme Court in line.

For the appointment of a cantonal (or municipal) judge, IV.C.4 st. 4 gives the competence to the
HJPC of BiH (it excepts only the judges of the Constitutional Court of the Federation), and V.11 st. 2
(VI.7 st. 3) to the "Visoko sudsko i tužilačko vijeće Federacije". One appointment, two different
bodies, each the one the Constitution names: no body honours both (`collide_cantonal`,
`collide_municipal`).

**Whether it is genuine depends on how the amendments are ordered.**

* Read as one consolidated act (docs/method.md: provisions of one act, amendments included once
  consolidated, are never ordered by *lex posterior*), V.11 st. 2 is strictly narrower than IV.C.4
  st. 4 (cantonal judges only, against all judges but the Constitutional Court's), so by the
  framework's rules *lex specialis* settles the collision in favour of V.11 st. 2 (`settled_specialis`,
  `not_genuine_as_one_act`): the "Visoko sudsko i tužilačko vijeće Federacije" would appoint.
* Read with each amendment as the act that wrote its provision, IV.C.4 st. 4 (Amendment CIII, 2004) is
  later and more general, V.11 st. 2 (Amendment LXII, 2002) earlier and more special: *lex posterior
  generalis* against *lex prior specialis*, rules pointing opposite ways, a genuine conflict
  (`genuine_if_amendments_ordered`). IV.C.4 st. 4 also states its own exception ("osim sudija Ustavnog
  suda Federacije"), which argues against reading a second, unstated one for cantonal and municipal
  judges.

The text alone does not settle which reading holds; the first makes the Constitution give the
appointment of most of its judges to a body that, apart from these two items and a transitional
sentence in IV.C.6 st. 5 ("zakonom kojim se osniva Visoko sudsko i tužilačko vijeće Federacije"), it no
longer mentions. Whether that body still exists is a matter of law not in the corpus (the state law
on the HJPC of BiH is not ingested).
-/

namespace BihLaw.Findings.Bih0029CrossCheck

open BihLaw

/-- The courts of the Federation (čl. IV.C.1: "sudovi Federacije …, kantonalni sudovi … i općinski
sudovi"). -/
inductive Court where
  | constitutional
  | supreme
  | cantonal
  | municipal
  deriving Repr, DecidableEq

/-- The appointment of a judge (president of the court included) to a court in the Federation. -/
structure Appointment where
  court : Court
  deriving Repr, DecidableEq

/-- The body that appoints the judge. -/
inductive Body where
  | hjpcBiH
  | hjpcFederation
  | other
  deriving Repr, DecidableEq

def gazette : String :=
  "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08, 79/22, 80/22"

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
    gazette, article }

/-- čl. IV.C.4 st. 4: "Nadležnosti Visokog sudskog i tužilačkog vijeća [Bosne i Hercegovine], između
ostalog, uključuju imenovanje … sudija, osim sudija Ustavnog suda Federacije". Condition: a judge of a
court in the Federation other than its Constitutional Court. -/
def hjpcBiH : Norm Appointment Body :=
  { source := src "čl. IV.C.4 st. 4", scope := fun a => a.court ≠ .constitutional,
    deontic := .duty fun _ b => b = .hjpcBiH }

/-- čl. V.11 st. 2: "Sudije kantonalnih sudova, uključujući i predsjednike sudova, odabira, imenuje …
Visoko sudsko i tužilačko vijeće Federacije u skladu sa zakonom." Condition: a judge of a cantonal
court. -/
def cantonalHjpcF : Norm Appointment Body :=
  { source := src "čl. V.11 st. 2", scope := fun a => a.court = .cantonal,
    deontic := .duty fun _ b => b = .hjpcFederation }

/-- čl. VI.7 st. 3: "Sudije općinskih sudova, uključujući i predsjednike sudova, odabira, imenuje …
Visoko sudsko i tužilačko vijeće Federacije u skladu sa zakonom." Condition: a judge of a municipal
court. -/
def municipalHjpcF : Norm Appointment Body :=
  { source := src "čl. VI.7 st. 3", scope := fun a => a.court = .municipal,
    deontic := .duty fun _ b => b = .hjpcFederation }

def cantonalJudge : Appointment := { court := .cantonal }
def municipalJudge : Appointment := { court := .municipal }

theorem clash : ∀ b : Body, ¬ (b = .hjpcBiH ∧ b = .hjpcFederation) := by
  intro b ⟨h₁, h₂⟩
  rw [h₁] at h₂
  cases h₂

/-- Appointing a cantonal judge: IV.C.4 st. 4 names the HJPC of BiH, V.11 st. 2 the HJPC of the
Federation. -/
theorem collide_cantonal : Collide hjpcBiH cantonalHjpcF cantonalJudge :=
  ⟨Norm.applies_of_no_exceptions rfl (by decide : Court.cantonal ≠ .constitutional), Norm.applies_of_no_exceptions rfl rfl, clash⟩

/-- Appointing a municipal judge: IV.C.4 st. 4 against VI.7 st. 3. -/
theorem collide_municipal : Collide hjpcBiH municipalHjpcF municipalJudge :=
  ⟨Norm.applies_of_no_exceptions rfl (by decide : Court.municipal ≠ .constitutional), Norm.applies_of_no_exceptions rfl rfl, clash⟩

/-- As one consolidated act, V.11 st. 2 is the more special provision and nothing points the other
way: by the framework's rules *lex specialis* settles the collision. -/
theorem settled_specialis : Settled cantonalHjpcF hjpcBiH :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun t (h : t.court = .cantonal) => by
        show t.court ≠ .constitutional
        rw [h]; decide,
      ⟨{ court := .supreme }, (by decide : Court.supreme ≠ .constitutional),
        fun h => by cases (h : Court.supreme = .cantonal)⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_as_one_act : ¬ GenuineConflict hjpcBiH cantonalHjpcF :=
  fun ⟨_, hg⟩ => not_genuine_of_settled (Or.inr settled_specialis) hg

theorem settled_specialis_municipal : Settled municipalHjpcF hjpcBiH :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun t (h : t.court = .municipal) => by
        show t.court ≠ .constitutional
        rw [h]; decide,
      ⟨{ court := .supreme }, (by decide : Court.supreme ≠ .constitutional),
        fun h => by cases (h : Court.supreme = .municipal)⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same provisions, each with the amendment that wrote it as its act: IV.C.4 st. 4 as changed by
Amendment CIII (20/04), V.11 st. 2 by Amendment LXII (22/02). Only the years were read (from the
gazette numbers in the source's footnotes); day and month are given as 00, which keeps the order. -/
def hjpcBiHDated : Norm Appointment Body :=
  { hjpcBiH with
    source := { src "čl. IV.C.4 st. 4" with act := "Amandman CIII na Ustav Federacije Bosne i Hercegovine" },
    enacted := 20040000 }

def cantonalHjpcFDated : Norm Appointment Body :=
  { cantonalHjpcF with
    source := { src "čl. V.11 st. 2" with act := "Amandman LXII na Ustav Federacije Bosne i Hercegovine" },
    enacted := 20020000 }

/-- Ordered so, the later general provision and the earlier special one point opposite ways, and the
collision over a cantonal judge is genuine. -/
theorem genuine_if_amendments_ordered : GenuineConflict hjpcBiHDated cantonalHjpcFDated :=
  ⟨cantonalJudge,
    ⟨Norm.applies_of_no_exceptions rfl (by decide : Court.cantonal ≠ .constitutional), Norm.applies_of_no_exceptions rfl rfl, clash⟩,
    (unsettled_specialis_posterior (a := cantonalHjpcFDated) (b := hjpcBiHDated)
      ⟨rfl, rfl,
        fun t (h : t.court = .cantonal) => by
          show t.court ≠ .constitutional
          rw [h]; decide,
        ⟨{ court := .supreme }, (by decide : Court.supreme ≠ .constitutional),
          fun h => by cases (h : Court.supreme = .cantonal)⟩⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩).symm⟩

end BihLaw.Findings.Bih0029CrossCheck
