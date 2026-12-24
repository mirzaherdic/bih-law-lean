import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0831, cross-check (MH-1147)

Second formalization, written without reading `BihLaw.Findings.Bih0831` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` and
`corpus/canton-sarajevo/zakon-o-visokom-obrazovanju/`.

**The state law.** Okvirni zakon o visokom obrazovanju, čl. 18 st. 2: "Za rektora može biti izabran nastavnik u
naučnonastavnom zvanju redovnog profesora koji ispunjava uslove za to zvanje na univerzitetu na kojem se prijavljuje."
Čl. 27 st. 1 tells the kinds of titles apart ('nastavna, naučnonastavna ili umjetnička'); čl. 28 sets the conditions of
the 'naučnonastavna', čl. 29 those of the 'umjetničkonastavna' titles. Čl. 65 excepts theological institutions. Čl. 63:
cantonal laws are to be brought into line; only what the act does not regulate is left to them.

**The canton's law.** Zakon o visokom obrazovanju (Kanton Sarajevo), čl. 63:

* st. 2: "Za rektora javnog univerziteta može biti izabran član akademskog osoblja koji ima izbor u naučno-nastavno
  zvanje redovnog profesora, naučno zvanje naučnog savjetnika ili u umjetničko-nastavno zvanje redovnog profesora sa
  odbranjenim doktoratom umjetnosti, odnosno nauka, koji je u radnom odnosu sa punim radnim vremenom na tom
  univerzitetu."
* st. 3: "Za rektora privatnog univerziteta može biti izabran član akademskog osoblja koji ima izbor u naučno-nastavno
  zvanje vanrednog ili redovnog profesora, naučno zvanje naučnog savjetnika ili višeg naučnog saradnika te u
  umjetničko-nastavno zvanje vanrednog ili redovnog profesora, koji je u radnom odnosu sa punim radnim vremenom na tom
  univerzitetu, uz podnošenje izjave …"

Čl. 3 tač. c: 'akademsko osoblje' are persons elected to academic titles; čl. 111 st. 2: these are the
'naučno-nastavna' and 'umjetničko-nastavna' titles; čl. 119 st. 2: one title at a time at one institution. The
scientific titles (naučni savjetnik, viši naučni saradnik) are not among them: a scientific adviser is a member of the
academic staff only with an academic title besides.

**Readings.**

* 'Može biti izabran' in the framework law names who is eligible: only such a teacher may be elected. Read as a mere
  permission it would set no condition at all, and 'koji ispunjava uslove' would say nothing.
* St. 2 of čl. 18 says 'za rektora' without 'javnog', unlike st. 1, 3 and 4. Read narrowly it would concern public
  universities only; the main conflict is at a public university and holds on both readings
  (`conflict_uska`). The conflict at a private university needs the wide one.
* The doctorate in st. 2 of the canton's article is read with the art-teaching title only, as the sentence is built.
-/

namespace BihLaw.Findings.Bih0831CrossCheck

open BihLaw

/-- The kinds of academic titles a university awards (framework law čl. 27 st. 2, canton čl. 111 st. 2). -/
inductive Vrsta where
  | naucnoNastavno
  | umjetnickoNastavno
  deriving Repr, DecidableEq

inductive Zvanje where
  | redovniProfesor
  | vanredniProfesor
  | docent
  | saradnik
  deriving Repr, DecidableEq

/-- Titles of scientific research staff. -/
inductive NaucnoZvanje where
  | naucniSavjetnik
  | visiNaucniSaradnik
  | drugo
  deriving Repr, DecidableEq

/-- Someone who stands for election as rector of a university in Kanton Sarajevo. -/
structure Kandidat where
  /-- a public university -/
  javni : Bool
  /-- a theological institution (čl. 65 of the framework law) -/
  teoloska : Bool
  /-- the academic title that makes the person a member of the academic staff, if any -/
  akademsko : Option (Vrsta × Zvanje)
  /-- the scientific title, if any -/
  naucno : Option NaucnoZvanje
  /-- a defended doctorate of arts or science -/
  doktorat : Bool
  /-- meets the conditions of the title 'redovni profesor' in a scientific-teaching title at this university -/
  uslovi : Bool
  /-- employed full time at this university -/
  punoRadnoVrijeme : Bool
  /-- gave the statement of čl. 63 st. 3 -/
  izjava : Bool
  deriving Repr, DecidableEq

/-- Whether the senate elects the candidate rector. -/
inductive Odluka where
  | izabran
  | nijeIzabran
  deriving Repr, DecidableEq

def srcOkvirni : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article := "čl. 18 st. 2" }

def srcKS (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

/-- Framework law čl. 18 st. 2: only a teacher in the scientific-teaching title of full professor, who meets the
conditions of that title there, is elected rector. Not at a theological institution (čl. 65). -/
def samoRedovni : Norm Kandidat Odluka :=
  { source := srcOkvirni, enacted := 20070815,
    scope := fun _ => True,
    exceptions := [{ source := { srcOkvirni with article := "čl. 65" }, holds := fun k => k.teoloska = true }],
    deontic := .duty fun k c => c = .izabran →
      k.akademsko = some (.naucnoNastavno, .redovniProfesor) ∧ k.uslovi = true }

/-- The titles of canton čl. 63 st. 2. -/
def ZvanjeJavni (k : Kandidat) : Prop :=
  k.akademsko = some (.naucnoNastavno, .redovniProfesor) ∨
  k.naucno = some .naucniSavjetnik ∨
  (k.akademsko = some (.umjetnickoNastavno, .redovniProfesor) ∧ k.doktorat = true)

/-- The titles of canton čl. 63 st. 3. -/
def ZvanjePrivatni (k : Kandidat) : Prop :=
  (∃ v, k.akademsko = some (v, .redovniProfesor) ∨ k.akademsko = some (v, .vanredniProfesor)) ∨
  k.naucno = some .naucniSavjetnik ∨ k.naucno = some .visiNaucniSaradnik

/-- Canton čl. 63 st. 2: who may be elected rector of a public university. -/
def stav2 : Norm Kandidat Odluka :=
  { source := srcKS "čl. 63 st. 2", enacted := 20220916,
    scope := fun k => k.javni = true ∧ k.akademsko.isSome = true ∧ ZvanjeJavni k ∧ k.punoRadnoVrijeme = true,
    deontic := .permission fun _ c => c = .izabran }

/-- Canton čl. 63 st. 3: who may be elected rector of a private university. -/
def stav3 : Norm Kandidat Odluka :=
  { source := srcKS "čl. 63 st. 3", enacted := 20220916,
    scope := fun k => k.javni = false ∧ k.akademsko.isSome = true ∧ ZvanjePrivatni k ∧ k.punoRadnoVrijeme = true ∧
      k.izjava = true,
    deontic := .permission fun _ c => c = .izabran }

/-- A full professor of an art-teaching title at a public university, with a doctorate of arts. -/
def umjetnik : Kandidat := ⟨true, false, some (.umjetnickoNastavno, .redovniProfesor), none, true, false, true, false⟩

/-- An associate professor at a public university who also holds the title of scientific adviser. -/
def savjetnik : Kandidat :=
  ⟨true, false, some (.naucnoNastavno, .vanredniProfesor), some .naucniSavjetnik, true, false, true, false⟩

/-- An associate professor at a private university. -/
def vanredni : Kandidat := ⟨false, false, some (.naucnoNastavno, .vanredniProfesor), none, true, false, true, true⟩

/-- An associate professor at a private university who also holds the title of senior research fellow. -/
def visiSaradnik : Kandidat := { vanredni with naucno := some .visiNaucniSaradnik }

theorem samoRedovni_applies {k : Kandidat} (h : k.teoloska = false) : samoRedovni.applies k := by
  refine ⟨trivial, ?_⟩
  intro e he
  rw [List.mem_singleton.mp he]
  show ¬ k.teoloska = true
  rw [h]
  exact Bool.false_ne_true

/-- Whoever the canton admits without the scientific-teaching title of full professor is a collision. -/
theorem genuine_of {a : Norm Kandidat Odluka} {k : Kandidat} (ha : a.applies k)
    (hd : a.deontic = .permission fun _ c => c = .izabran)
    (hj : a.source.jurisdiction = .canton "Sarajevo") (hy : ¬ a.yields samoRedovni.source)
    (ht : k.teoloska = false) (hz : k.akademsko ≠ some (.naucnoNastavno, .redovniProfesor)) :
    GenuineConflict a samoRedovni := by
  refine ⟨k, ⟨ha, samoRedovni_applies ht, ?_⟩,
    unsettled_of_order_ne (by rw [hj]; intro h; cases h) hy (fun h => h)⟩
  rw [hd]
  exact ⟨.izabran, rfl, fun h => hz (h rfl).1⟩

/-- A full professor in an art-teaching title with a doctorate of arts, employed full time at a public university in
Kanton Sarajevo, stands for rector. The canton admits them; the framework law asks for the scientific-teaching title. -/
theorem conflict : GenuineConflict stav2 samoRedovni :=
  genuine_of (k := umjetnik)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr (Or.inr ⟨rfl, rfl⟩), rfl⟩)
    rfl rfl (fun h => h) rfl (by decide)

/-- A scientific adviser who teaches as an associate professor at a public university. -/
theorem conflict_savjetnik : GenuineConflict stav2 samoRedovni :=
  genuine_of (k := savjetnik)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr (Or.inl rfl), rfl⟩)
    rfl rfl (fun h => h) rfl (by decide)

/-- An associate professor at a private university. -/
theorem conflict_privatni : GenuineConflict stav3 samoRedovni :=
  genuine_of (k := vanredni)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl ⟨_, Or.inr rfl⟩, rfl, rfl⟩)
    rfl rfl (fun h => h) rfl (by decide)

/-- A senior research fellow who teaches as an associate professor at a private university. -/
theorem conflict_visi_saradnik : GenuineConflict stav3 samoRedovni :=
  genuine_of (k := visiSaradnik)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr (Or.inr rfl), rfl, rfl⟩)
    rfl rfl (fun h => h) rfl (by decide)

/-- The narrow reading of čl. 18 st. 2 (public universities only) keeps the main conflict. -/
theorem conflict_uska :
    GenuineConflict stav2 { samoRedovni with scope := fun k => k.javni = true } := by
  refine ⟨umjetnik, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr (Or.inr ⟨rfl, rfl⟩), rfl⟩,
    ⟨rfl, (samoRedovni_applies (k := umjetnik) rfl).2⟩, .izabran, rfl, ?_⟩,
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩
  intro h
  exact absurd (h rfl).1 (by decide)

/-! ## Control -/

/-- A full professor in a scientific-teaching title who meets its conditions may be elected under both laws. -/
theorem no_collision_redovni {k : Kandidat} (h : k.akademsko = some (.naucnoNastavno, .redovniProfesor))
    (hu : k.uslovi = true) : ¬ Collide stav2 samoRedovni k :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => ⟨h, hu⟩

end BihLaw.Findings.Bih0831CrossCheck
