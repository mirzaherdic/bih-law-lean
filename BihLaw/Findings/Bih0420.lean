import BihLaw.Definitions

/-!
# BIH-0420 (rejected): "sportista" in the RS Zakon o sportu (čl. 21 st. 1 tač. 5 against čl. 24 st. 1)

`definition_defect`, failure `unsatisfiable` as recorded (MH-509), rejected in MH-534. Text: Zakon o sportu Republike
Srpske (Službeni glasnik Republike Srpske 79/20; the original act, no amending act, `corpus/rs/
zakon-o-sportu-republike-srpske/meta.json`). Čl. 21 has one unnumbered paragraph and is cited as "čl. 21 st. 1".

The act defines the athlete twice for the whole act:

* čl. 21 ("Izrazi i pojmovi koji se koriste u ovom zakonu", "Pojedini pojmovi koji se koriste u ovom zakonu imaju
  sljedeće značenje:") tač. 5: "sportista je lice koje se bavi sportskim aktivnostima", with tač. 1: "sportska
  aktivnost je svaki oblik fizičke aktivnosti koja obuhvata fizičko vježbanje, sportski trening, ostvarivanje rezultata
  na takmičenju, sportsko-rekreativna aktivnost, sportska manifestacija ili stručno usavršavanje i osposobljavanje
  građana, koja se obavlja samostalno ili u sportskoj i drugoj organizaciji u oblasti sporta".
* čl. 24 ("Sportista") st. 1: "Sportista je lice koje se bavi sportom, priprema za sportska takmičenja i učestvuje u
  njima."

**The candidate's reading** (`Role.full`): čl. 24 st. 1 is a full definition, so preparing for and taking part in
competitions are conditions of the term. Then a member of a running club who trains for recreation and never competes
is an athlete under tač. 5 and is not under čl. 24 st. 1: no meaning satisfies both (`full_unsatisfiable`).

**Why the candidate is rejected** (`Role.description`): the act does not read čl. 24 st. 1 so. It speaks, again and
again, of athletes who do not compete:

* čl. 21 st. 1 tač. 8: "sportista takmičar je sportista koji učestvuje na sportskom takmičenju …": if every athlete
  competed, every athlete would be a "sportista takmičar" and the act would not need the term, which it uses for duties
  of their own (čl. 53 st. 2, čl. 120 st. 3, 4 and 6 tač. 5, čl. 124 st. 1 and 3, čl. 164 st. 1 tač. 11);
* čl. 25 st. 2 sets apart the "sportiste-amatera kojem se obezbjeđuju novčana sredstva ili druga materijalna davanja za
  bavljenje sportom i učestvuje u takmičenjima" from the amateur athletes of st. 1;
* čl. 130 st. 1 gives the Priznanje to the athlete "prestankom takmičarskog bavljenja sportom", and st. 2 speaks of the
  "Sportista koji se takmičarski bavi sportom" past 40: an athlete who no longer competes is still a sportista;
* čl. 21 st. 1 tač. 22 calls recreational sport a sports activity that "može imati i takmičarski karakter", and čl. 24
  st. 2 and 3 themselves speak, as tač. 5 does, of the athlete who "bavi se sportskim aktivnostima".

Read as a condition, čl. 24 st. 1 would empty those provisions. Read as the act applies it, st. 1 describes the
athlete the chapter is mostly about, the competitor, and has no force of its own; tač. 5 with tač. 1 says who is an
athlete. The definitions then have a meaning (`description_satisfiable`, the rejection) and fix it
(`description_determined`).
-/

namespace BihLaw.Findings.Bih0420

open BihLaw BihLaw.Definitions

def zos (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o sportu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 79/20", article }

/-- The terms the set defines: the athlete (čl. 21 st. 1 tač. 5, čl. 24 st. 1) and the sports activity (tač. 1),
which tač. 5 uses. -/
inductive Term where
  | sportista | sportskaAktivnost
  deriving DecidableEq, Repr

/-- The forms tač. 1 lists, and any other. -/
inductive Oblik where
  | fizickoVjezbanje | sportskiTrening | rezultatNaTakmicenju | sportskoRekreativna | sportskaManifestacija
  | strucnoUsavrsavanje | drugo
  deriving DecidableEq, Repr

/-- An activity, with the facts tač. 1 asks about. -/
structure Aktivnost where
  /-- "oblik fizičke aktivnosti". -/
  fizicka : Bool
  /-- What it consists of ("koja obuhvata …"). -/
  oblik : Oblik
  /-- "koja se obavlja samostalno ili u sportskoj i drugoj organizaciji u oblasti sporta". -/
  samostalnoIliUOrganizaciji : Bool
  deriving DecidableEq, Repr

/-- A person, with the activities the person engages in ("bavi se") and the facts čl. 24 st. 1 asks about. -/
structure Lice where
  /-- The activities the person engages in. -/
  aktivnosti : List Aktivnost
  /-- čl. 24 st. 1: "bavi se sportom". -/
  baviSeSportom : Bool
  /-- čl. 24 st. 1: "priprema za sportska takmičenja". -/
  pripremaZaTakmicenja : Bool
  /-- čl. 24 st. 1: "učestvuje u njima". -/
  ucestvujeUTakmicenjima : Bool
  deriving Repr

/-- The things the terms apply to: persons (athletes) and activities (sports activities). -/
inductive Stvar where
  | lice (x : Lice)
  | aktivnost (a : Aktivnost)

/-- tač. 1's forms. -/
def oblikTac1 : Oblik → Bool
  | .drugo => false
  | _ => true

/-- čl. 21 st. 1 tač. 1: "sportska aktivnost je svaki oblik fizičke aktivnosti koja obuhvata fizičko vježbanje,
sportski trening, ostvarivanje rezultata na takmičenju, sportsko-rekreativna aktivnost, sportska manifestacija ili
stručno usavršavanje i osposobljavanje građana, koja se obavlja samostalno ili u sportskoj i drugoj organizaciji u
oblasti sporta". Scope: "Pojedini pojmovi koji se koriste u ovom zakonu imaju sljedeće značenje". A person is no
sports activity. -/
def defTac1 : Definition Term Stvar :=
  { term := .sportskaAktivnost, source := zos "čl. 21 st. 1 tač. 1",
    scope := "Pojedini pojmovi koji se koriste u ovom zakonu imaju sljedeće značenje",
    quote := "sportska aktivnost je svaki oblik fizičke aktivnosti koja obuhvata fizičko vježbanje, sportski trening, ostvarivanje rezultata na takmičenju, sportsko-rekreativna aktivnost, sportska manifestacija ili stručno usavršavanje i osposobljavanje građana, koja se obavlja samostalno ili u sportskoj i drugoj organizaciji u oblasti sporta",
    meaning := fun _ s => match s with
      | .aktivnost a => a.fizicka && oblikTac1 a.oblik && a.samostalnoIliUOrganizaciji
      | .lice _ => false }

/-- čl. 21 st. 1 tač. 5: "sportista je lice koje se bavi sportskim aktivnostima". An activity is no athlete. -/
def defTac5 : Definition Term Stvar :=
  { term := .sportista, source := zos "čl. 21 st. 1 tač. 5",
    scope := "Pojedini pojmovi koji se koriste u ovom zakonu imaju sljedeće značenje",
    quote := "sportista je lice koje se bavi sportskim aktivnostima,",
    meaning := fun m s => match s with
      | .lice x => x.aktivnosti.any (fun a => m .sportskaAktivnost (.aktivnost a))
      | .aktivnost _ => false }

/-- What čl. 24 st. 1 does with the term: a full definition (its conditions necessary and sufficient), or a description
of the athlete the chapter is mostly about, with no force of its own. -/
inductive Role where
  | full | description
  deriving DecidableEq, Repr

/-- čl. 24 st. 1: "Sportista je lice koje se bavi sportom, priprema za sportska takmičenja i učestvuje u njima." No
scope words: the act's scope. -/
def def24 (r : Role) : Definition Term Stvar :=
  { term := .sportista, source := zos "čl. 24 st. 1", scope := "",
    quote := "Sportista je lice koje se bavi sportom, priprema za sportska takmičenja i učestvuje u njima.",
    meaning := fun m s => match r with
      | .full => match s with
        | .lice x => x.baviSeSportom && x.pripremaZaTakmicenja && x.ucestvujeUTakmicenjima
        | .aktivnost _ => false
      | .description => m .sportista s }

def sportista (r : Role) : DefinitionSet Term Stvar :=
  { defs := [defTac1, defTac5, def24 r],
    defined := by intro t; cases t <;> simp [defTac1, defTac5, def24],
    readings := [
      { words := "Sportista je lice koje se bavi sportom, priprema za sportska takmičenja i učestvuje u njima.",
        source := zos "čl. 24 st. 1",
        taken := match r with
          | .full => "a full definition: preparing for and taking part in competitions are conditions of the term (the candidate's reading, MH-509)"
          | .description => "a description of the athlete the chapter is mostly about, the competitor, with no force of its own; čl. 21 st. 1 tač. 5 with tač. 1 says who is an athlete"
        why := "čl. 21 st. 1 tač. 8 defines 'sportista takmičar' as the 'sportista koji učestvuje na sportskom takmičenju' and the act uses it for duties of its own (čl. 120, 124, 164 st. 1 tač. 11); čl. 25 st. 2 sets apart the amateur who 'učestvuje u takmičenjima'; čl. 130 st. 1 and 2 speak of the athlete who has stopped, or not yet stopped, competing; čl. 24 st. 2 and 3 speak of 'sportskim aktivnostima' as tač. 5 does. Read as a condition, st. 1 would empty those provisions. Read as a sufficient condition, the result would be the same: whoever takes part in competitions engages in 'ostvarivanje rezultata na takmičenju', a sports activity." },
      { words := "koja se obavlja samostalno ili u sportskoj i drugoj organizaciji u oblasti sporta",
        source := zos "čl. 21 st. 1 tač. 1",
        taken := "a fact of the activity (`samostalnoIliUOrganizaciji`): 'sportska organizacija' (tač. 4, which uses 'sportiste') is not written as a term",
        why := "a sportska organizacija is an organisation 'osnovana radi obavljanja sportskih aktivnosti', so an activity in it is one in an organisation in the field of sport whether or not it has athletes; the circle sportista – sportska aktivnost – sportska organizacija adds no case (MH-509 REVIEW #43). The witness trains on his own ('samostalno'), so nothing turns on it." },
      { words := "lice koje se bavi sportskim aktivnostima",
        source := zos "čl. 21 st. 1 tač. 5",
        taken := "engaging in at least one sports activity suffices",
        why := "the plural names the kind of conduct; the witness engages in one, physical exercise for recreation, which tač. 1 lists twice ('fizičko vježbanje', 'sportsko-rekreativna aktivnost')" }] }

/-- The witness's activity: physical exercise, three times a week, on his own. -/
def trcanje : Aktivnost :=
  { fizicka := true, oblik := .fizickoVjezbanje, samostalnoIliUOrganizaciji := true }

/-- The candidate's witness: a recreational runner who trains and never enters a competition. -/
def rekreativac : Lice :=
  { aktivnosti := [trcanje], baviSeSportom := true, pripremaZaTakmicenja := false, ucestvujeUTakmicenjima := false }

/-- On the candidate's reading, the definitions have no meaning: tač. 5 with tač. 1 makes the runner an athlete (he
engages in physical exercise, a sports activity), čl. 24 st. 1 read as a full definition does not (he neither prepares
for nor takes part in competitions). -/
theorem full_unsatisfiable : DefinitionUnsatisfiable (sportista .full) := by
  apply unsatisfiable_of
  intro m hm
  have h₁ := congrFun (hm defTac1 (by simp [sportista])) (.aktivnost trcanje)
  have h₅ := congrFun (hm defTac5 (by simp [sportista])) (.lice rekreativac)
  have h₂₄ := congrFun (hm (def24 .full) (by simp [sportista])) (.lice rekreativac)
  simp only [defTac1, defTac5, def24, rekreativac, trcanje, oblikTac1, List.any_cons, List.any_nil,
    Bool.or_false, Bool.true_and, Bool.and_false] at h₁ h₅ h₂₄
  rw [h₁] at h₅
  rw [h₅] at h₂₄
  exact absurd h₂₄ (by decide)

/-- The meaning tač. 1 and tač. 5 give. -/
def meaning21 : Term → Stvar → Bool
  | .sportskaAktivnost => fun s => match s with
    | .aktivnost a => a.fizicka && oblikTac1 a.oblik && a.samostalnoIliUOrganizaciji
    | .lice _ => false
  | .sportista => fun s => match s with
    | .lice x => x.aktivnosti.any (fun a => a.fizicka && oblikTac1 a.oblik && a.samostalnoIliUOrganizaciji)
    | .aktivnost _ => false

/-- **The rejection.** On the act's reading of čl. 24 st. 1 as a description, the meaning of čl. 21 st. 1 tač. 1 and 5
satisfies the definitions. -/
theorem description_satisfiable : ¬ DefinitionUnsatisfiable (sportista .description) :=
  not_unsatisfiable_of_satisfied (m := meaning21) (by
    intro d hd
    simp only [sportista, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl | rfl <;> funext s <;> cases s <;> rfl)

/-- … and fixes it: any two meanings that satisfy the definitions on that reading agree. -/
theorem description_determined : (sportista .description).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂
  have a₁ := h₁ defTac1 (by simp [sportista])
  have a₂ := h₂ defTac1 (by simp [sportista])
  have s₁ := h₁ defTac5 (by simp [sportista])
  have s₂ := h₂ defTac5 (by simp [sportista])
  simp only [defTac1, defTac5] at a₁ a₂ s₁ s₂
  intro t
  cases t
  · rw [s₁, s₂]
    funext s
    cases s with
    | lice x => simp only [a₁, a₂]
    | aktivnost _ => rfl
  · rw [a₁, a₂]

/-- The runner is an athlete in that meaning: recreation counts, as tač. 1 and tač. 22 say. -/
theorem rekreativac_sportista : meaning21 .sportista (.lice rekreativac) = true := rfl

end BihLaw.Findings.Bih0420
