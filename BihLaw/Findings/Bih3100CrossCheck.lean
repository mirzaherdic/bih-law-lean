import BihLaw.Defeasible

/-!
# BIH-3100, cross-check (MH-3698)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o srednjoj školi (Službene novine Srednjobosanskog kantona 11/01,
17/04, 15/12), čl. 1–5, 24–26, 37–39, 60–80a, 97, 116–122; Pravilnik o vrednovanju i ocjenjivanju učenika u srednjoj
školi (Službene novine Srednjobosanskog kantona 4/13), read whole.

## Readings

* *Law čl. 70 st. 2* leaves the way of finishing two grades in one year to the school's rules. Where these lay down a
  way, the pupil's faster progress runs in that way. Where they are silent, st. 2 asks nothing of it.
* *Rulebook čl. 27 st. 5*: 'može' gives the faster progress itself; 's tim da jedan razred završi redovno, pohađanjem
  nastave, a sljedeći (stariji) razred pripremanjem i polaganjem ispita' is the condition on how it is done.
* *Conditions*: the law asks for 'izuzetne sposobnosti' and 'odličan uspjeh'; the rulebook for 'izuzetan uspjeh u
  prethodnom razredu, s prosječnom ocjenom odličan' and 'uzorno vladanje'. The two 'izuzetn-' terms are for the school
  to judge (`OpenTerm`).
* *čl. 27 st. 6* sends to the school's statute only for the pupils of st. 1 (sportsmen, artists, competitors).
* *15/12 čl. 1 st. (2)* (quoted in the law's `meta.json`): 'Bliži propis o napredovanju, vrednovanju i ocjenjivanju
  učenika donosi Ministarstvo'. It is later than čl. 70 and of the same rank, and names 'napredovanje'. It may take in
  the faster progress of čl. 70 (then nothing collides, `no_collision_if_ministry_regulates`), or leave čl. 70 st. 2, the
  special and earlier rule, as it is. No words decide.
-/

namespace BihLaw.Findings.Bih3100CrossCheck

def zakon (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o srednjoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04, 15/12", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
    act := "Pravilnik o vrednovanju i ocjenjivanju učenika u srednjoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 4/13", article }

/-- How one grade is finished. -/
inductive Oblik where
  | pohadjanje | ispiti
  deriving DecidableEq

/-- How the two grades of the year are finished: the lower and the next one. -/
structure Nacin where
  nizi : Oblik
  visi : Oblik
  deriving DecidableEq

/-- A pupil who is to finish two grades in one school year. -/
structure Ucenik where
  /-- Excellent success, in the previous grade with the average grade 'odličan'. -/
  odlicanUspjeh : Bool
  uzornoVladanje : Bool
  /-- The way the school's rules lay down, if they lay one down. -/
  nacinPoPravilimaSkole : Option Nacin

/-- Law čl. 70 st. 1. -/
def izuzetneSposobnosti : OpenTerm Ucenik :=
  { term := "izuzetne sposobnosti", source := zakon "čl. 70 st. 1", decidedBy := "nastavničko vijeće srednje škole",
    why := "No measure of ability is given; the school judges the pupil." }

/-- Rulebook čl. 27 st. 5. -/
def izuzetanUspjeh : OpenTerm Ucenik :=
  { term := "izuzetan uspjeh", source := pravilnik "čl. 27 st. 5",
    decidedBy := "nastavničko vijeće srednje škole, through the commission it sets up",
    why := "The text adds the average grade 'odličan' and does not say whether that is enough." }

/-- Law čl. 70: "Učenik koji u toku obrazovanja pokazuje izuzetne sposobnosti i ima odličan uspjeh, može brže
napredovati, odnosno završiti dva razreda u toku jedne školske godine." (st. 1) "Pravilima srednje škole utvrđuje se
način bržeg napredovanja, odnosno završetka dvaju razreda u toku jedne školske godine." (st. 2) -/
def poPravilimaSkole : Norm Ucenik Nacin :=
  { source := zakon "čl. 70 st. 2",
    scope := fun s => izuzetneSposobnosti.Holds s ∧ s.odlicanUspjeh = true ∧ s.nacinPoPravilimaSkole.isSome = true,
    deontic := .duty fun s c => s.nacinPoPravilimaSkole = some c }

/-- Rulebook čl. 27 st. 5: "Učenik koji u toku obrazovanja pokaže izuzetan uspjeh u prethodnom razredu, s prosječnom
ocjenom odličan i ima uzorno vladanje, može brže napredovati, odnosno završiti dva razreda u toku jedne školske godine,
s tim da jedan razred završi redovno, pohađanjem nastave, a sljedeći (stariji) razred pripremanjem i polaganjem
ispita, …" -/
def redovnoPaIspiti : Norm Ucenik Nacin :=
  { source := pravilnik "čl. 27 st. 5",
    scope := fun s => izuzetanUspjeh.Holds s ∧ s.odlicanUspjeh = true ∧ s.uzornoVladanje = true,
    deontic := .duty fun _ c => c = ⟨.pohadjanje, .ispiti⟩ }

/-- An excellent pupil with exemplary conduct, in a school whose rules have both grades finished by examinations. -/
def witness : Ucenik :=
  { odlicanUspjeh := true, uzornoVladanje := true, nacinPoPravilimaSkole := some ⟨.ispiti, .ispiti⟩ }

/-- If the school finds the pupil of `witness` exceptional in both senses, its rules, to which the law leaves the way,
have both grades finished by examinations, and the rulebook the first by attendance. A bylaw against a law of the
same canton, neither yielding. -/
theorem conflict (h : Determined [izuzetneSposobnosti, izuzetanUspjeh] witness) :
    GenuineConflict poPravilimaSkole redovnoPaIspiti := by
  have h1 : izuzetneSposobnosti.Holds witness := h _ (by simp)
  have h2 : izuzetanUspjeh.Holds witness := h _ (by simp)
  refine ⟨witness, ⟨⟨⟨h1, rfl, rfl⟩, by simp [poPravilimaSkole]⟩, ⟨⟨h2, rfl, rfl⟩, by simp [redovnoPaIspiti]⟩, ?_⟩, ?_⟩
  · intro c ⟨hc1, hc2⟩
    have hc1' : some (Nacin.mk .ispiti .ispiti) = some c := hc1
    have hc2' : c = Nacin.mk .pohadjanje .ispiti := hc2
    rw [hc2'] at hc1'
    cases hc1'
  · exact unsettled_of_rank_ne (by simp [poPravilimaSkole, redovnoPaIspiti, zakon, pravilnik]) (fun h => h) (fun h => h)

/-- Control: nothing collides where the school's rules lay down the rulebook's way. -/
theorem no_collision_same_way (s : Ucenik) (h : s.nacinPoPravilimaSkole = some ⟨.pohadjanje, .ispiti⟩) :
    ¬ Collide poPravilimaSkole redovnoPaIspiti s :=
  fun hc => hc.2.2 ⟨.pohadjanje, .ispiti⟩ ⟨h, rfl⟩

/-- Control: nor where they lay down none. -/
theorem no_collision_silent_rules (s : Ucenik) (h : s.nacinPoPravilimaSkole = none) :
    ¬ Collide poPravilimaSkole redovnoPaIspiti s := by
  intro ⟨⟨⟨_, _, ha⟩, _⟩, _⟩
  rw [h] at ha
  cases ha

/-- The other reading: since 15/12 the Ministry regulates faster progress too, for the pupils its rulebook covers. -/
def propisMinistarstva : Exception Ucenik :=
  { source := zakon "15/12 čl. 1 st. 2", holds := redovnoPaIspiti.scope }

def poPravilimaOsimPropisa : Norm Ucenik Nacin :=
  { poPravilimaSkole with exceptions := [propisMinistarstva] }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_ministry_regulates (s : Ucenik) : ¬ Collide poPravilimaOsimPropisa redovnoPaIspiti s := by
  intro ⟨⟨_, he⟩, ⟨hb, _⟩, _⟩
  exact he propisMinistarstva (by simp [poPravilimaOsimPropisa]) hb

end BihLaw.Findings.Bih3100CrossCheck
