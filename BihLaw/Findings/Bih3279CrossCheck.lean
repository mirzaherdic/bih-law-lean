import BihLaw.Defeasible

/-!
# BIH-3279, cross-check (MH-2412)

An institution's name in Cyrillic in the Posavina canton (Županija Posavska): the law on institutions (Zakon o ustanovama
čl. 22 st. 1) requires the Latin script; the canton's Constitution (čl. 10 st. 2) makes Latin and Cyrillic
official scripts. Second formalization, written from the articles without the first one.
-/

namespace BihLaw.Findings.Bih3279CrossCheck

/-- The institution whose name is chosen. -/
structure Institution where
  /-- Entered in the canton's register of institutions, with its seat in the canton (čl. 25: 'Sjedište ustanove ne može biti izvan područja Županije.';
  čl. 66 st. 1). -/
  inCanton : Bool
  /-- It performs a public service (čl. 1 st. 2: 'a te djelatnosti spadaju u javnu službu'; čl. 6 st. 1; čl. 7 st. 1: the canton and the
municipalities found them). -/
  publicService : Bool
  /-- Founded to protect and promote the education, culture and information of members of a national or ethnic
  community or minority (čl. 22 st. 3). -/
  forCommunity : Bool
  /-- It is itself a body of public authority ('tijelo vlasti'); used only by the control below. -/
  authority : Bool

inductive Language where
  | hrvatski | bosanski | srpski | other
  deriving DecidableEq

inductive Script where
  | latinica | cirilica | other
  deriving DecidableEq

/-- The conduct: the name the institution bears, by language and script. Single foreign words
(čl. 22, st. 2) are left out: they concern the language, not the script. -/
structure Name where
  language : Language
  script : Script

/-- 'Službeni jezik': "Službeni jezici Županije su: hrvatski jezik, bosanski jezik i srpski jezik." (čl. 10 st. 1 of the Constitution). -/
def Official (l : Language) : Prop := l = .hrvatski ∨ l = .bosanski ∨ l = .srpski

/-- "Ustanova koja je osnovana u svrhu zaštite i promicanja odgoja, obrazovanja, kulture i informiranja
pripadnika nacionalne i etničke zajednice ili manjine može imati dvojezični naziv i to na hrvatskom jeziku, ispisan latiničnim
pismom i jeziku te nacionalne i etničke zajednice ili manjine."
(čl. 22 st. 3). The institutions with a rule of their own are taken out of st. 1 altogether, the widest reading. -/
def communityException : Exception Institution where
  source := { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o ustanovama",
              gazette := "Narodne novine Županije Posavske 5/98", article := "čl. 22 st. 3" }
  holds s := s.forCommunity = true

/-- "Naziv ustanove mora biti na službenom jeziku i latiničnom pismu." (čl. 22 st. 1). It binds every institution
under the law, public or not. 'Službeni jezik' is read as any language official today. -/
def latinName : Norm Institution Name where
  source := { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o ustanovama",
              gazette := "Narodne novine Županije Posavske 5/98", article := "čl. 22 st. 1" }
  enacted := 19980901
  scope s := s.inCanton = true
  exceptions := [communityException]
  deontic := .duty fun _ n => Official n.language ∧ n.script = .latinica

/-- "Službena pisma su latinica i ćirilica." (čl. 10 st. 2). An official script may be used in official matters.
Read here only for institutions that perform a public service, whose name is entered in the register kept by the cantonal
court (čl. 66) and displayed on the building (čl. 24 st. 2). That is an inference: the paragraph names no user.
It allows either script and orders neither. Written by Amendment XXXIII, 18/21 (adopted 16. 12. 2021; čl. 86: in force 'u ponoć onog dana kada ih Skupština usvoji').
Between different ranks the date decides nothing. -/
def officialScripts : Norm Institution Name where
  source := { jurisdiction := .canton "Posavski", rank := .constitution, act := "Ustav Županije Posavske",
              gazette := "Narodne novine Županije Posavske 15/23 (pročišćeni tekst; 1/96, 3/96, 7/99, 3/00, 5/00, 7/04, 18/21)",
              article := "čl. 10 st. 2" }
  enacted := 20211216
  scope s := s.inCanton = true ∧ s.publicService = true
  deontic := .permission fun _ n => Official n.language ∧ (n.script = .latinica ∨ n.script = .cirilica)

/-- A public institution founded by a municipality of the canton, not for one community. -/
def witness : Institution :=
  { inCanton := true, publicService := true, forCommunity := false, authority := false }

theorem collision : Collide latinName officialScripts witness := by
  refine ⟨⟨rfl, ?_⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ⟨.srpski, .cirilica⟩, ⟨Or.inr (Or.inr rfl), Or.inr rfl⟩, ?_⟩
  · intro e he
    simp [latinName] at he
    subst he
    simp [communityException, witness]
  · intro e he
    cases he
  · intro h
    cases h.2

/-- Witness: a school or other public institution, founded by a municipality of the canton and entered in the register,
takes a name in the Serbian language written in Cyrillic. The Constitution makes that language and script official
in the canton; the law on institutions requires the Latin script. The two are of different rank and neither has a
clause giving way, so only *lex superior* orders them, which leaves the law's rule unlawful there. -/
theorem conflict : GenuineConflict latinName officialScripts :=
  ⟨witness, collision, unsettled_of_rank_ne (by decide) id id⟩

/-- The Constitution's norm is the one to apply. -/
theorem constitution_prevails : Prevails officialScripts latinName witness :=
  (superior_beats_posterior (a := officialScripts) (b := latinName) rfl (by decide) id id
    collision.2.1 collision.1).2

/-- Control: a name in an official language and in Latin satisfies the law and is allowed by the Constitution; the
collision is only about a Cyrillic name. -/
theorem latin_meets_both (l : Language) (h : Official l) :
    (Official l ∧ Script.latinica = .latinica) ∧
      (Official l ∧ (Script.latinica = .latinica ∨ Script.latinica = .cirilica)) :=
  ⟨⟨h, rfl⟩, h, Or.inl rfl⟩

/-- The other reading of čl. 10 st. 2: it speaks only of what bodies of authority themselves write. -/
def officialScriptsOfAuthorities : Norm Institution Name :=
  { officialScripts with scope := fun s => s.inCanton = true ∧ s.authority = true }

/-- Control: on that reading nothing collides for an institution that is no body of authority. -/
theorem no_collision_if_authorities_only (s : Institution) (h : s.authority = false) :
    ¬ Collide latinName officialScriptsOfAuthorities s := by
  intro hc
  have h' : s.authority = true := hc.2.1.1.2
  rw [h] at h'
  cases h'

/-- Control: nor for an institution of one community, which čl. 22 st. 3 takes out of st. 1. -/
theorem no_collision_for_community (s : Institution) (h : s.forCommunity = true) :
    ¬ Collide latinName officialScripts s :=
  not_collide_of_defeated_left ⟨communityException, by simp [latinName], h⟩

end BihLaw.Findings.Bih3279CrossCheck
