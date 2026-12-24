import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0836, cross-check (MH-1148)

Second formalization, written without reading `BihLaw.Findings.Bih0836` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` and
`corpus/canton-sarajevo/zakon-o-visokom-obrazovanju/`.

**The law.**

* Okvirni zakon čl. 28, 'minimalni uslovi za izbor … u naučnonastavna zvanja': "vanredni profesor: proveden najmanje jedan
  izborni period u zvanju docenta, te najmanje pet naučnih radova objavljenih u priznatim publikacijama, objavljena knjiga
  i originalni stručni uspjeh kao što je projekat, patent ili originalni metod, sve nakon izbora u zvanje docenta,
  mentorstvo kandidata za stepen drugog ciklusa"; "redovni profesor: proveden najmanje jedan izborni period u zvanju
  vanrednog profesora, najmanje dvije objavljene knjige, najmanje osam naučnih radova …, te uspješno mentorstvo kandidata
  za stepen drugog i trećeg ciklusa".
* KS čl. 127 st. 2: "U slučaju da kandidat pri izboru u akademsko zvanje nije ispunio neki od sljedećih uslova: objavljena
  knjiga, mentorstvo ili originalni stručni uspjeh …, navedeni uslov može biti zamijenjen": tač. a) a book by three
  additional papers in relevant databases or three original achievements; c) third-cycle mentorship by an additional paper
  and/or two additional second-cycle mentorships; d) second-cycle mentorship by one additional paper 'i projekat, patent
  ili metod ili povećane administrativno-stručne obaveze'; e) a project, patent or method by one original paper or
  increased duties; f) the achievement by two additional papers in relevant databases or a book.

**Readings.**

* 'Minimalni uslovi' with 'najmanje': nothing in čl. 28 lets one of them be replaced, and a canton may only add.
* Tač. c) is garbled ('s jedan dodatna naučna rada … dva dodatna mentorstva') and tač. d) joins its parts by 'i … ili'.
  Both are read here in the way that asks most of the candidate (the paper **and** the other part). A looser reading only
  widens the permission. The proofs for the book and the achievement do not need either.
* The framework law asks for the achievement only of an associate professor, so tač. e) and f) collide with it only there.
* The canton asks for more mentorships (two; three and one) than the framework law's least, one per cycle. Replacing the
  surplus collides with nothing; the collision needs a candidate with none.
* Čl. 28 is for scientific-teaching titles; the artistic ones are under čl. 29.

**Why both bind.** The framework law sets 'osnovne principe i standarde za sticanje visokog obrazovanja u Bosni i
Hercegovini' (čl. 2 st. 1), and 'kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona'
(čl. 63 st. 1); cantons regulate only 'pitanja … koja nisu regulirana ovim zakonom' (st. 2). It does not apply to
'teološke fakultete, visoke teološke škole i akademije' (čl. 65). Neither act has a clause giving way to the other here.
-/

namespace BihLaw.Findings.Bih0836CrossCheck

open BihLaw

inductive Zvanje where
  | vanredniProfesor
  | redovniProfesor
  deriving Repr, DecidableEq

/-- A candidate for associate or full professor in Kanton Sarajevo. Results count since the last election (Okvirni zakon
čl. 32; KS čl. 119 st. 1). The fields `za…` are results additional to the prescribed ones, each offered in place of one
condition, so that none is counted twice. -/
structure Situation where
  zvanje : Zvanje
  /-- a scientific-teaching title; `false`: an artistic-teaching one -/
  naucnoNastavno : Bool
  /-- a theological faculty, college or academy (Okvirni zakon čl. 65) -/
  teoloska : Bool
  /-- at least one election period spent in the lower title -/
  proveoPeriod : Bool
  /-- papers in recognized publications, without the additional ones -/
  radova : Nat
  /-- of them, in relevant scientific databases -/
  radovaUBazama : Nat
  knjiga : Nat
  /-- original professional achievements: project, patent, original method -/
  uspjeha : Nat
  /-- successful second-cycle mentorships -/
  mentorstvaDrugi : Nat
  /-- successful third-cycle mentorships -/
  mentorstvaTreci : Nat
  /-- papers in relevant databases, or achievements, offered for one missing book (tač. a) -/
  radovaZaKnjigu : Nat
  uspjehaZaKnjigu : Nat
  /-- papers and additional second-cycle mentorships offered for the third-cycle mentorship (tač. c) -/
  radovaZaTreci : Nat
  mentorstavaZaTreci : Nat
  /-- papers offered for one second-cycle mentorship, and a project, patent or method or increased duties (tač. d) -/
  radovaZaDrugi : Nat
  projektIliObavezeZaDrugi : Bool
  /-- an original paper or increased duties offered for a project, patent or method (tač. e) -/
  radIliObavezeZaProjekt : Bool
  /-- papers in relevant databases, or books, offered for one missing achievement (tač. f) -/
  radovaZaUspjeh : Nat
  knjigaZaUspjeh : Nat
  deriving Repr, DecidableEq

inductive Odluka where
  | izabran
  | nijeIzabran
  deriving Repr, DecidableEq

/-- The least of čl. 28 of the framework law for the two titles. -/
def Minimum28 (s : Situation) : Prop :=
  s.proveoPeriod = true ∧
  match s.zvanje with
  | .vanredniProfesor => 5 ≤ s.radova ∧ 1 ≤ s.knjiga ∧ 1 ≤ s.uspjeha ∧ 1 ≤ s.mentorstvaDrugi
  | .redovniProfesor => 8 ≤ s.radova ∧ 2 ≤ s.knjiga ∧ 1 ≤ s.mentorstvaDrugi ∧ 1 ≤ s.mentorstvaTreci

/-- `ima` of the `treba` prescribed results, or one short and the replacement given. -/
def IspunjenIliZamijenjen (ima treba : Nat) (zamjena : Prop) : Prop :=
  treba ≤ ima ∨ (treba ≤ ima + 1 ∧ zamjena)

def zamjenaKnjige (s : Situation) : Prop := 3 ≤ s.radovaZaKnjigu ∨ 3 ≤ s.uspjehaZaKnjigu
def zamjenaTreceg (s : Situation) : Prop := 1 ≤ s.radovaZaTreci ∧ 2 ≤ s.mentorstavaZaTreci
def zamjenaDrugog (s : Situation) : Prop := 1 ≤ s.radovaZaDrugi ∧ s.projektIliObavezeZaDrugi = true
def zamjenaUspjeha (s : Situation) : Prop :=
  s.radIliObavezeZaProjekt = true ∨ 2 ≤ s.radovaZaUspjeh ∨ 1 ≤ s.knjigaZaUspjeh

/-- KS čl. 112 st. 2 tač. e), f), each of the three conditions of čl. 127 st. 2 met or replaced. The time and the papers
cannot be replaced (tač. b, a chapter for a paper, is left out: no paper is missing here). -/
def UsloviSaZamjenama (s : Situation) : Prop :=
  s.proveoPeriod = true ∧
  match s.zvanje with
  | .vanredniProfesor => 5 ≤ s.radova ∧ 2 ≤ s.radovaUBazama ∧ IspunjenIliZamijenjen s.knjiga 1 (zamjenaKnjige s) ∧
      IspunjenIliZamijenjen s.uspjeha 1 (zamjenaUspjeha s) ∧
      IspunjenIliZamijenjen s.mentorstvaDrugi 2 (zamjenaDrugog s)
  | .redovniProfesor => 8 ≤ s.radova ∧ 4 ≤ s.radovaUBazama ∧ IspunjenIliZamijenjen s.knjiga 2 (zamjenaKnjige s) ∧
      IspunjenIliZamijenjen s.uspjeha 2 (zamjenaUspjeha s) ∧
      IspunjenIliZamijenjen s.mentorstvaDrugi 3 (zamjenaDrugog s) ∧
      IspunjenIliZamijenjen s.mentorstvaTreci 1 (zamjenaTreceg s)

def srcOkvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def srcKs (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

/-- Okvirni zakon čl. 28: nobody is elected associate or full professor in a scientific-teaching title without the minimum
conditions; outside theological institutions (čl. 65). -/
def okvirni28 : Norm Situation Odluka :=
  { source := srcOkvirni "čl. 28", enacted := 20070815,
    scope := fun s => s.naucnoNastavno = true ∧ s.teoloska = false,
    deontic := .duty fun s c => c = .izabran → Minimum28 s }

/-- KS čl. 127 st. 2 with čl. 112 st. 2 tač. e), f): a candidate for a scientific-teaching title who meets the conditions,
with the book, the mentorship or the achievement replaced as tač. a), c)–f) say, may be elected. -/
def ks127 : Norm Situation Odluka :=
  { source := srcKs "čl. 127 st. 2", enacted := 20220916,
    scope := fun s => s.naucnoNastavno = true ∧ UsloviSaZamjenama s,
    deontic := .permission fun _ c => c = .izabran }

/-- Wherever both govern a candidate short of the framework law's minimum, they collide. -/
theorem collide_ispod_minimuma {s : Situation} (h₁ : okvirni28.applies s) (h₂ : ks127.applies s) (h : ¬ Minimum28 s) :
    Collide okvirni28 ks127 s :=
  ⟨h₁, h₂, .izabran, rfl, fun hd => h (hd rfl)⟩

/-- An associate professor's candidate with everything but a book, and three additional papers (tač. a). -/
def bezKnjige : Situation :=
  { zvanje := .vanredniProfesor, naucnoNastavno := true, teoloska := false, proveoPeriod := true, radova := 5,
    radovaUBazama := 2, knjiga := 0, uspjeha := 1, mentorstvaDrugi := 2, mentorstvaTreci := 0, radovaZaKnjigu := 3,
    uspjehaZaKnjigu := 0, radovaZaTreci := 0, mentorstavaZaTreci := 0, radovaZaDrugi := 0,
    projektIliObavezeZaDrugi := false, radIliObavezeZaProjekt := false, radovaZaUspjeh := 0, knjigaZaUspjeh := 0 }

/-- The same with a book but no achievement, and two additional papers (tač. f). -/
def bezUspjeha : Situation :=
  { bezKnjige with knjiga := 1, radovaZaKnjigu := 0, uspjeha := 0, radovaZaUspjeh := 2 }

/-- A full professor's candidate with one book of two, and three additional papers (tač. a). -/
def jednaKnjiga : Situation :=
  { bezKnjige with zvanje := .redovniProfesor, radova := 8, radovaUBazama := 4, knjiga := 1, uspjeha := 2,
                   mentorstvaDrugi := 3, mentorstvaTreci := 1 }

/-- A full professor's candidate without a third-cycle mentorship, with a paper and two more second-cycle mentorships
(tač. c). -/
def bezTreceg : Situation :=
  { jednaKnjiga with knjiga := 2, radovaZaKnjigu := 0, mentorstvaTreci := 0, radovaZaTreci := 1,
                     mentorstavaZaTreci := 2 }

theorem collide_bezKnjige : Collide okvirni28 ks127 bezKnjige := by
  refine collide_ispod_minimuma (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, ?_⟩) ?_ <;>
  simp [UsloviSaZamjenama, Minimum28, IspunjenIliZamijenjen, zamjenaKnjige, bezKnjige]

theorem collide_bezUspjeha : Collide okvirni28 ks127 bezUspjeha := by
  refine collide_ispod_minimuma (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, ?_⟩) ?_ <;>
  simp [UsloviSaZamjenama, Minimum28, IspunjenIliZamijenjen, zamjenaUspjeha, bezUspjeha, bezKnjige]

theorem collide_jednaKnjiga : Collide okvirni28 ks127 jednaKnjiga := by
  refine collide_ispod_minimuma (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, ?_⟩) ?_ <;>
  simp [UsloviSaZamjenama, Minimum28, IspunjenIliZamijenjen, zamjenaKnjige, jednaKnjiga, bezKnjige]

theorem collide_bezTreceg : Collide okvirni28 ks127 bezTreceg := by
  refine collide_ispod_minimuma (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, ?_⟩) ?_ <;>
  simp [UsloviSaZamjenama, Minimum28, IspunjenIliZamijenjen, zamjenaTreceg, bezTreceg, jednaKnjiga, bezKnjige]

/-- A docent of the University of Sarajevo with a whole period behind them, five papers (two in relevant databases), a
project and two second-cycle mentorships, but no book, offers three more papers in relevant databases. The cantonal law
lets them be elected associate professor; the framework law asks for a published book. The two legal orders differ and
neither law yields. -/
theorem conflict : GenuineConflict okvirni28 ks127 :=
  ⟨bezKnjige, collide_bezKnjige, unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩

/-! ## Control -/

/-- A candidate at or over the framework law's minimum (one short only of the canton's own surplus, say a second
mentorship) may be elected under both. -/
theorem no_collision_minimum {s : Situation} (h : Minimum28 s) : ¬ Collide okvirni28 ks127 s := by
  intro ⟨_, _, _, _, hn⟩
  exact hn fun _ => h

end BihLaw.Findings.Bih0836CrossCheck
