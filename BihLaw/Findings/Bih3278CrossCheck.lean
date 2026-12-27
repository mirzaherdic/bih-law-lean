import BihLaw.Defeasible

/-!
# BIH-3278, cross-check (MH-2412)

An institution's name in Cyrillic in Kanton 10 (Hercegbosanska županija): the law on institutions (Zakon o ustanovama
čl. 22 st. 1) requires the Latin script; the canton's Constitution (čl. 10 st. 2) makes Latin and Cyrillic
official scripts. Second formalization, written from the articles without the first one.
-/

namespace BihLaw.Findings.Bih3278CrossCheck

/-- The institution whose name is chosen. -/
structure Institution where
  /-- Entered in the canton's register of institutions, with its seat in the canton (čl. 25: 'Sjedište ustanove ne može biti izvan područja županije.';
  čl. 66 st. 1). -/
  inCanton : Bool
  /-- It performs a public service (čl. 6 st. 1: 'Javna ustanova osniva se za obavljanje djelatnosti … ako je zakonom određeno da se ona obavlja kao
javna služba'; čl. 7 st. 1: the canton and the municipalities found them). -/
  publicService : Bool
  /-- Founded to protect and promote the education, culture and information of members of a national or ethnic
  community or minority (čl. 22 st. 2). -/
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
(čl. 22, the second sentence of st. 1) are left out: they concern the language, not the script. -/
structure Name where
  language : Language
  script : Script

/-- 'Službeni jezik': "Službeni jezici Županije su jezici kojima govore: Hrvati, Srbi i Bošnjaci." (čl. 10 st. 1 of the Constitution). -/
def Official (l : Language) : Prop := l = .hrvatski ∨ l = .bosanski ∨ l = .srpski

/-- "Ustanova koja je osnovana u svrhu zaštite i promicanja odgoja, obrazovanja, kulture i informiranja
pripadnika nacionalne i etničke zajednice ili manjine može imati dvojezični naziv i to na hrvatskom jeziku, ispisan latiničnim
pismom i jeziku i pismu te nacionalne i etničke zajednice ili manjine."
(čl. 22 st. 2). The institutions with a rule of their own are taken out of st. 1 altogether, the widest reading. -/
def communityException : Exception Institution where
  source := { jurisdiction := .canton "10", rank := .law, act := "Zakon o ustanovama",
              gazette := "Narodne novine Hercegbosanske županije 10/98", article := "čl. 22 st. 2" }
  holds s := s.forCommunity = true

/-- "Naziv ustanove mora biti na službenom jeziku i latiničnom pismu." (čl. 22 st. 1). It binds every institution
under the law, public or not. 'Službeni jezik' is read as any language official today. -/
def latinName : Norm Institution Name where
  source := { jurisdiction := .canton "10", rank := .law, act := "Zakon o ustanovama",
              gazette := "Narodne novine Hercegbosanske županije 10/98", article := "čl. 22 st. 1" }
  enacted := 19980711
  scope s := s.inCanton = true
  exceptions := [communityException]
  deontic := .duty fun _ n => Official n.language ∧ n.script = .latinica

/-- "Službena pisma su latinica i ćirilica." (čl. 10 st. 2). An official script may be used in official matters.
Read here only for institutions that perform a public service, whose name is entered in the register kept by the cantonal
court (čl. 66) and displayed on the building (čl. 24 st. 2). That is an inference: the paragraph names no user.
It allows either script and orders neither. Written by Amendment VI, 10/05 (adopted 11. 10. 2005, published 20. 11. 2005, the date used here; between different ranks it decides nothing). -/
def officialScripts : Norm Institution Name where
  source := { jurisdiction := .canton "10", rank := .constitution, act := "Ustav Hercegbosanske županije",
              gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst; first published in 1/96), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)",
              article := "čl. 10 st. 2" }
  enacted := 20051120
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

/-- Control: nor for an institution of one community, which čl. 22 st. 2 takes out of st. 1. -/
theorem no_collision_for_community (s : Institution) (h : s.forCommunity = true) :
    ¬ Collide latinName officialScripts s :=
  not_collide_of_defeated_left ⟨communityException, by simp [latinName], h⟩

end BihLaw.Findings.Bih3278CrossCheck
