import BihLaw.Defeasible

/-!
# BIH-3279: the name of an institution in Županija Posavska only in the Latin script (Zakon o ustanovama čl. 22 st. 1) vs Cyrillic is an official script (Ustav Županije Posavske čl. 10 st. 2)

Zakon o ustanovama (Narodne novine Županije Posavske 5/98):
* čl. 22 st. 1: 'Naziv ustanove mora biti na službenom jeziku i latiničnom pismu.'
* čl. 22 st. 2: the name may contain single foreign words. It does not touch the script and is not modelled.
* čl. 22 st. 3: an institution founded to protect and promote the education, culture and information of members of a national and ethnic community or
  minority 'može imati dvojezični naziv i to na hrvatskom jeziku, ispisan latiničnim pismom i jeziku te nacionalne i etničke zajednice ili manjine'.
* čl. 23: the institution must use its name as entered in the court register.

Ustav Županije Posavske čl. 10 (official consolidated text 15/23; the words are those of Amendment XXXIII, 18/21):
* st. 1: 'Službeni jezici Županije su: hrvatski jezik, bosanski jezik i srpski jezik.'
* st. 2: 'Službena pisma su latinica i ćirilica.'
* st. 3: 'Ostali jezici mogu se koristiti kao sredstvo komunikacije i nastave.'

Modelling choices.
* Situation: an institution is given its name. Conduct: the language and script of the name, taken as one name in one script.
* **'službenom jeziku'**: the law does not say which language is official. All three languages of čl. 10 st. 1 are taken as official, the reading least
  favourable to a conflict, so that only the script collides.
* **Reading of čl. 10 st. 2**: an official script is one in which a public body in the canton may act, as in BIH-1870 (proved against the federal
  Constitution) and BIH-1863 (another canton's own constitution). The canton acts under this Constitution (čl. 12 st. 1 a) and so does a municipality (čl. 55 st. 1 a).
  The permission is therefore limited to institutions founded by the canton or a municipality (čl. 7 st. 1 items 1 and 2 of the law). Whether it also reaches
  the name a private founder chooses is not claimed. Čl. 10 does not say that a name must be in both scripts.
* Čl. 10 st. 3 is about other languages and is not used.
* **Priority.** One legal order, different ranks. The Constitution is the norm to apply (`constitution_prevails`), but *lex superior* does not settle a pair,
  and neither the later nor the special rule reaches across ranks (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih3279

inductive Language where
  | bosnian
  | croatian
  | serbian
  | other
  deriving DecidableEq, Repr

inductive Script where
  | latin
  | cyrillic
  deriving DecidableEq, Repr

/-- An institution that is given its name. -/
structure Institution where
  /-- Founded by the canton or by one or more municipalities. -/
  publicFounder : Bool
  /-- Founded for the purpose čl. 22 st. 3 names (a national and ethnic community or minority). -/
  forCommunity : Bool
  deriving DecidableEq, Repr

structure Name where
  language : Language
  script : Script
  deriving DecidableEq, Repr

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o ustanovama"
    gazette := "Narodne novine Županije Posavske 5/98", article }

/-- Čl. 22 st. 3 (quoted above): these institutions may have a bilingual name. All of them are taken out of st. 1, though the Croatian name stays in the
Latin script: the reading least favourable to a conflict. -/
def communityName : Exception Institution :=
  { source := cantonSource "čl. 22 st. 3"
    holds := fun i => i.forCommunity = true }

/-- Čl. 22 st. 1 (quoted above). Conditions encoded: every institution. Compliant: a name in an official language and in the Latin script. In force
1. 9. 1998 (čl. 71). -/
def latinName : Norm Institution Name :=
  { source := cantonSource "čl. 22 st. 1"
    enacted := 19980901
    scope := fun _ => True
    exceptions := [communityName]
    deontic := .duty fun _ n => n.language ≠ .other ∧ n.script = .latin }

/-- Čl. 10 st. 2, with the languages of st. 1 (quoted above). Conditions encoded: a publicly founded institution. Allowed: a name in any of the three
official languages, in either official script. `enacted` is not given: čl. 10 has these words from Amendment XXXIII (18/21, adopted 16. 12. 2021); nothing here depends on it. -/
def officialScripts : Norm Institution Name :=
  { source :=
      { jurisdiction := .canton "Posavski", rank := .constitution, act := "Ustav Županije Posavske"
        gazette := "Narodne novine Županije Posavske 15/23 (pročišćeni tekst; 1/96, 3/96, 7/99, 3/00, 5/00, 7/04, 18/21)"
        article := "čl. 10 st. 2" }
    scope := fun i => i.publicFounder = true
    deontic := .permission fun _ n => n.language ≠ .other }

/-- Witness: a municipal library, open to everyone. -/
def witness : Institution := { publicFounder := true, forCommunity := false }

theorem latin_applies (i : Institution) (h : i.forCommunity = false) : latinName.applies i := by
  refine ⟨trivial, fun e he hh => ?_⟩
  have he' : e = communityName := List.mem_singleton.mp he
  subst he'
  have ht : i.forCommunity = true := hh
  rw [h] at ht
  cases ht

theorem unsettled : ¬ Settled latinName officialScripts ∧ ¬ Settled officialScripts latinName :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The script alone: in any official language, for every publicly founded institution not founded for a community or minority. -/
theorem conflict_every_language (i : Institution) (hp : i.publicFounder = true) (hc : i.forCommunity = false) (l : Language)
    (hl : l ≠ .other) : GenuineConflictAt latinName officialScripts i :=
  ⟨⟨latin_applies i hc, Norm.applies_of_no_exceptions rfl hp, ⟨l, .cyrillic⟩, hl, fun h => Script.noConfusion h.2⟩, unsettled⟩

/-- A municipality founds a library and names it in Serbian, in Cyrillic: an official language and script of the canton (čl. 10 st. 1, 2), but not the
script čl. 22 st. 1 requires. -/
theorem conflict : GenuineConflict latinName officialScripts :=
  ⟨witness, conflict_every_language witness rfl rfl .serbian (by decide)⟩

/-- Control: a name in the Latin script, in whichever official language, meets čl. 22 st. 1. Only the script collides. -/
theorem latin_script_complies (i : Institution) (n : Name) (hl : n.language ≠ .other) (hs : n.script = .latin) :
    ∃ f, latinName.deontic = .duty f ∧ f i n :=
  ⟨_, rfl, hl, hs⟩

/-- The Constitution is the norm to apply, whatever the dates. The defect of the law stays. -/
theorem constitution_prevails : Prevails officialScripts latinName witness :=
  (superior_beats_posterior (a := officialScripts) (b := latinName) (s := witness) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl rfl) (latin_applies witness rfl)).2

/-- Control: čl. 10 st. 2 read as fixing the scripts of the canton's own authorities only, so that it reaches no institution. -/
def authoritiesOnly : Norm Institution Name := { officialScripts with scope := fun _ => False }

theorem no_collision_if_authorities_only (i : Institution) : ¬ Collide latinName authoritiesOnly i :=
  fun h => h.2.1.1

/-- Control: an institution founded for a community or minority is left out. -/
theorem no_collision_community (i : Institution) (h : i.forCommunity = true) : ¬ Collide latinName officialScripts i :=
  not_collide_of_defeated_left ⟨communityName, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih3279
