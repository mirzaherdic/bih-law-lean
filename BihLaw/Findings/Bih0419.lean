import BihLaw.Definitions

/-!
# BIH-0419 (rejected): "Investitor" in the USK Zakon o prostornom uređenju i građenju (čl. 4 tač. qq against čl. 91 st. 1)

`definition_defect`, failure `unsatisfiable` as recorded (MH-509), rejected in MH-534. Text: Zakon o prostornom
uređenju i građenju (Unsko-sanski kanton; Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26; the
official consolidated text of 8/25 with 8/26 applied, which changed only čl. 91 st. 5: `corpus/canton-unsko-sanski/
zakon-o-prostornom-uredjenju-i-gradjenju/meta.json`).

The act defines the investor twice for the whole act:

* čl. 4 ("Značenje pojedinih izraza", "Značenje izraza u ovom Zakonu:") tač. qq: "Investitor je pravna ili fizička
  osoba u čije ime se gradi građevina i vrše drugi zahvati u prostoru."
* čl. 91 ("Investitor") st. 1: "Investitor je pravna ili fizička osoba u čije ime i za čiji račun se gradi građevina i
  vrše drugi zahvati u prostoru u skladu sa odredbama ovog Zakona."

**The candidate's reading** (`Role.full`): čl. 91 st. 1 is a full definition, so building for one's own account is a
condition of the term. Then a company that builds flats for the market, in its own name and for the account of buyers
not yet known, is an investor under tač. qq and is not under čl. 91 st. 1: no meaning satisfies both
(`full_unsatisfiable`).

**Why the candidate is rejected** (`Role.sufficient`): the act does not read čl. 91 st. 1 so. The very next paragraph
names that company an investor and gives it a rule of its own: "Investitor koji gradi u svoje ime, a za račun
nepoznatog kupca (stanovi i druge građevine za tržište) može biti projektant i izvođač, dok reviziju glavnog projekta i
stručni nadzor mora povjeriti neovisnoj pravnoj osobi registrovanoj za poslove projektovanja i nadzora" (čl. 91 st. 2),
and čl. 170 st. 1 fines "pravna osoba koja gradi za nepoznatog kupca" that does not entrust supervision to another
legal person. Read as a condition, st. 1 would leave st. 2 a rule for nobody, in the same article. Read as the act
itself applies it, st. 1 describes the ordinary investor, who builds in his own name and for his own account: whoever
does so is an investor (a sufficient condition), and tač. qq ("u čije ime se gradi") says who else is one. The
definitions then have a meaning (`sufficient_satisfiable`, the rejection) and fix it (`sufficient_determined`). Read as
a description with no force at all, st. 1 gives the same result, since its case is inside tač. qq.

**The twin, "Nadzorni organ"** (weighed, not added). čl. 4 tač. tt: "Nadzorni organ je pravna osoba koja je registrovana
za poslove građenja i/ili projektovanja, a koja obavlja nadzor nad izvođenjem radova u građevinarstvu"; čl. 95 st. 1:
"Nadzorni organ je pravna osoba registrovana za poslove građenja i/ili projektovanja, koja u ime investitora obavlja
nadzor nad građenjem objekta." St. 1 adds "u ime investitora". The supervision of works the act knows is of two kinds:
the inspections' (čl. 148–154, by inspectors, not registered legal persons) and the supervision of construction
("stručni nadzor", "nadzor nad građenjem"), which the act makes the investor's to provide and entrust (čl. 91 st. 2, 4,
5; čl. 95 st. 2; čl. 121 st. 1, the investor reports "nadzornom organu"; čl. 124 tač. d, "rješenje o imenovanju
nadzornog organa"; čl. 136 st. 3; čl. 169 tač. a, b; čl. 170). Read as the act's supervision, tač. tt's "nadzor nad
izvođenjem radova" is always done for the investor, so the two definitions have the same cases and fix one meaning
(as "službena evidencija" in the Brčko ZUP, MH-509 REVIEW #3). A registered company that watches works for someone
else (a lender's monitor) does no supervision in the act's sense. Not a candidate.
-/

namespace BihLaw.Findings.Bih0419

open BihLaw BihLaw.Definitions

def zpug (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26", article }

/-- The one term the set defines. -/
inductive Term where
  | investitor
  deriving DecidableEq, Repr

/-- A legal or natural person with respect to one building or other works, with the facts tač. qq and čl. 91 st. 1
ask about. -/
structure Osoba where
  /-- "pravna ili fizička osoba". -/
  pravnaIliFizicka : Bool
  /-- The works are a "građevina" (čl. 4 tač. aa) that is being built (tač. n), or "drugi zahvati u prostoru"
  (tač. ii) being carried out. -/
  gradiSeIliZahvat : Bool
  /-- "u čije ime": the works are carried out in this person's name. -/
  uNjegovoIme : Bool
  /-- "za čiji račun": the works are carried out for this person's account. -/
  zaNjegovRacun : Bool
  deriving DecidableEq, Repr

/-- What čl. 91 st. 1 does with the term: a full definition (its conditions necessary and sufficient), or a sufficient
condition (the ordinary investor; others may be investors by tač. qq). -/
inductive Role where
  | full | sufficient
  deriving DecidableEq, Repr

/-- čl. 4 tač. qq: "Investitor je pravna ili fizička osoba u čije ime se gradi građevina i vrše drugi zahvati u
prostoru." Scope: "Značenje izraza u ovom Zakonu" (čl. 4, lead-in). -/
def defQq : Definition Term Osoba :=
  { term := .investitor, source := zpug "čl. 4 tač. qq", scope := "Značenje izraza u ovom Zakonu",
    quote := "Investitor je pravna ili fizička osoba u čije ime se gradi građevina i vrše drugi zahvati u prostoru.",
    meaning := fun _ x => x.pravnaIliFizicka && x.gradiSeIliZahvat && x.uNjegovoIme }

/-- The conditions čl. 91 st. 1 states. -/
def clan91 (x : Osoba) : Bool :=
  x.pravnaIliFizicka && x.gradiSeIliZahvat && x.uNjegovoIme && x.zaNjegovRacun

/-- čl. 91 st. 1: "Investitor je pravna ili fizička osoba u čije ime i za čiji račun se gradi građevina i vrše drugi
zahvati u prostoru u skladu sa odredbama ovog Zakona." No scope words: the act's scope. As a full definition: an
investor is exactly who meets its conditions. As a sufficient condition: whoever meets them is an investor, others may
be too. -/
def def91 (r : Role) : Definition Term Osoba :=
  { term := .investitor, source := zpug "čl. 91 st. 1", scope := "",
    quote := "Investitor je pravna ili fizička osoba u čije ime i za čiji račun se gradi građevina i vrše drugi zahvati u prostoru u skladu sa odredbama ovog Zakona.",
    meaning := fun m x => match r with
      | .full => clan91 x
      | .sufficient => clan91 x || m .investitor x }

def investitor (r : Role) : DefinitionSet Term Osoba :=
  { defs := [defQq, def91 r],
    defined := by intro t; cases t; exact ⟨defQq, by simp, rfl⟩,
    readings := [
      { words := "Investitor je pravna ili fizička osoba u čije ime i za čiji račun se gradi građevina",
        source := zpug "čl. 91 st. 1",
        taken := match r with
          | .full => "a full definition: building for one's own account is a condition of the term (the candidate's reading, MH-509)"
          | .sufficient => "a sufficient condition: it describes the ordinary investor, who builds in his own name and for his own account; tač. qq says who else is one"
        why := "čl. 91 st. 2 names 'Investitor koji gradi u svoje ime, a za račun nepoznatog kupca (stanovi i druge građevine za tržište)' and gives it its own rule on design, revision and supervision, and čl. 170 st. 1 fines 'pravna osoba koja gradi za nepoznatog kupca' under that rule; read as a condition, st. 1 would leave st. 2 of the same article without a case. Read as a description with no force, the result is the same as for a sufficient condition." },
      { words := "u čije ime se gradi građevina i vrše drugi zahvati u prostoru",
        source := zpug "čl. 4 tač. qq; čl. 91 st. 1",
        taken := "'i' joins two kinds of works: building a građevina or carrying out other works suffices",
        why := "an investor who builds a house carries out no other works and is plainly an investor (čl. 91 st. 3, 4); the witness builds a block of flats, a građevina, so nothing turns on it" },
      { words := "građevina / gradi / drugi zahvati u prostoru",
        source := zpug "čl. 4 tač. aa, n, ii",
        taken := "facts of the works (`gradiSeIliZahvat`), not terms of the set",
        why := "they are defined for the act but describe the works, not the person, and none of their definitions uses 'investitor', so their meaning is fixed apart from this set; the witness's block of flats is a građevina on any reading" },
      { words := "u skladu sa odredbama ovog Zakona",
        source := zpug "čl. 91 st. 1",
        taken := "not a condition of being an investor",
        why := "the act calls a person who builds without a permit an investor too (čl. 159 st. 1, 'investitor koji gradi protiv propisa i zakona'); the witness builds lawfully, so nothing turns on it" }] }

/-- The candidate's witness: a company that builds a block of flats for the market, in its own name and for the account
of buyers not yet known (čl. 91 st. 2). -/
def svjedok : Osoba :=
  { pravnaIliFizicka := true, gradiSeIliZahvat := true, uNjegovoIme := true, zaNjegovRacun := false }

/-- On the candidate's reading, the definitions have no meaning: tač. qq makes the developer an investor (the flats are
built in its name), čl. 91 st. 1 read as a full definition does not (they are not built for its account). -/
theorem full_unsatisfiable : DefinitionUnsatisfiable (investitor .full) := by
  apply unsatisfiable_of
  intro m hm
  have h₁ := congrFun (hm defQq (by simp [investitor])) svjedok
  have h₂ := congrFun (hm (def91 .full) (by simp [investitor])) svjedok
  simp only [defQq, def91, clan91, svjedok, Bool.true_and, Bool.and_false] at h₁ h₂
  rw [h₁] at h₂
  exact absurd h₂ (by decide)

/-- The meaning tač. qq gives. -/
def meaningQq : Term → Osoba → Bool
  | .investitor => fun x => x.pravnaIliFizicka && x.gradiSeIliZahvat && x.uNjegovoIme

/-- **The rejection.** On the act's reading of čl. 91 st. 1 as the ordinary case (a sufficient condition), the meaning
of tač. qq satisfies the definitions: whoever builds in his own name and for his own account builds in his own name. -/
theorem sufficient_satisfiable : ¬ DefinitionUnsatisfiable (investitor .sufficient) :=
  not_unsatisfiable_of_satisfied (m := meaningQq) (by
    intro d hd
    simp only [investitor, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl
    · funext x; rfl
    · funext x
      simp only [def91, meaningQq, clan91]
      cases x.pravnaIliFizicka <;> cases x.gradiSeIliZahvat <;> cases x.uNjegovoIme <;>
        cases x.zaNjegovRacun <;> rfl)

/-- … and fixes it: any two meanings that satisfy the definitions on that reading agree. -/
theorem sufficient_determined : (investitor .sufficient).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  cases t
  rw [h₁ defQq (by simp [investitor]), h₂ defQq (by simp [investitor])]
  rfl

/-- The developer of čl. 91 st. 2 is an investor in that meaning: the act's own case is covered. -/
theorem svjedok_investitor : meaningQq .investitor svjedok = true := rfl

end BihLaw.Findings.Bih0419
