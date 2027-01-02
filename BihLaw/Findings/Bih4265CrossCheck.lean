import BihLaw.Defeasible

/-!
# BIH-4265, second formalization (MH-3949)

Written from the claim and the articles alone. A decree of Posavina Canton orders 'sva tijela' to give the anti-corruption Office the
data it asks for when it checks an office-holder's property (čl. 16 st. 2). The FBiH law on the Tax Administration makes all data on a
taxpayer a tax secret, names who may be given it (čl. 3 tač. 4) and orders the Tax Administration to keep it (čl. 7).

Controls, each a reading on which nothing collides: the Office counted as the canton's Government; 'sva tijela' as bodies of the canton;
the list of recipients as open.
-/

namespace BihLaw.Findings.Bih4265CrossCheck

/-- Who holds the data asked for. -/
inductive Holder where
  | taxAdministration
  | cantonalBody
  deriving Repr, DecidableEq

/-- The Office asks a body for data on a person when it checks the declared property of an office-holder. -/
structure Situation where
  holder : Holder
  /-- 'relevantna za kontrole imovine nositelja javnih funkcija'. Property includes that of a close relative (law čl. 4 g). -/
  relevant : Bool
  /-- The data are on a taxpayer, by name: not in a form that cannot be tied to one (čl. 3 tač. 4, second exception). -/
  identifiedTaxpayer : Bool
  /-- The taxpayer declared in writing that the data are no tax secret (first exception). -/
  declaredNoSecret : Bool
  /-- Data on collection published under the law, or a due debt given to the media (third and fourth exceptions). -/
  publishedData : Bool
  /-- The taxpayer, here the relative, agreed in writing to the disclosure ('uz pisani pristanak poreznog obveznika'). -/
  taxpayerConsent : Bool
  /-- There is a suspicion of a misdemeanour or crime, and the recipient is competent for it (čl. 7: 'prosljeđuju informacije,
  uključujući porezne tajne, … nadležnim organima kada postoji sumnja'; čl. 3 tač. 4, bodies for tax liability and tax offences). -/
  suspicion : Bool
  deriving Repr, DecidableEq

/-- What the body does with the request. -/
inductive Conduct where
  | give
  | refuse
  deriving Repr, DecidableEq

def decreeSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .bylaw
    act := "Uredba o uspostavljanju i vođenju Registra osobnih podataka o imovini i postupku provjere imovine nositelja javnih funkcija u Županiji Posavskoj"
    gazette := "Narodne novine Županije Posavske 15/26", article := article }

def taxSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22", article := article }

/-- Čl. 16 st. 2, second sentence: "Sva tijela dužna su u roku i na način koji odredi Ured, dostaviti tražene podatke i obavještenja
relevantna za kontrole imovine nositelja javnih funkcija." No body and no secret is left out. -/
def mustGive : Norm Situation Conduct :=
  { source := decreeSource "čl. 16 st. 2"
    scope := fun s => s.relevant = true
    deontic := .duty fun _ c => c = .give }

/-- Čl. 7: the Tax Administration and its staff 'imaju obaveze i pravo da: … čuvaju porezne tajne'. Čl. 3 tač. 4: "Porezna tajna su sve
informacije ili podaci o poreznom obvezniku kojima raspolažu porezni organi, izuzev: …" and "mogu se dati": to bodies for tax liability
and tax offences, to foreign tax authorities, 'drugim licima uz pisani pristanak poreznog obveznika', to the Government and Parliament of
the Federation, the Government and Assembly of a canton, mayors and councils and 'svim federalnim organima uprave'. The Office is none of
these: it is a cantonal body in whose daily work the Government may not interfere (cantonal law čl. 5, čl. 7 st. 2). So it is one of the
'druga lica', whom the law gives the data only with the taxpayer's consent. -/
def keepSecret : Norm Situation Conduct :=
  { source := taxSource "čl. 7 with čl. 3 tač. 4"
    scope := fun s => s.holder = .taxAdministration ∧ s.identifiedTaxpayer = true ∧ s.declaredNoSecret = false ∧ s.publishedData = false
    exceptions :=
      [ { source := taxSource "čl. 3 tač. 4 (consent)", holds := fun s => s.taxpayerConsent = true },
        { source := taxSource "čl. 7 (suspicion)", holds := fun s => s.suspicion = true } ]
    deontic := .duty fun _ c => c ≠ .give }

/-- In a regular control drawn by lot (čl. 14 st. 2) the Office asks the Tax Administration for the income of an office-holder's spouse,
who has agreed to nothing. The consent in the form (law čl. 19 st. 4) is that of the office-holder who signs it. -/
def witness : Situation :=
  { holder := .taxAdministration, relevant := true, identifiedTaxpayer := true, declaredNoSecret := false, publishedData := false
    taxpayerConsent := false, suspicion := false }

theorem collide : Collide mustGive keepSecret witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, fun _ h => h.2 h.1⟩
  intro e he
  simp only [keepSecret, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> exact fun h => nomatch h

/-- **BIH-4265.** The decree orders the Tax Administration to give the spouse's data; the federal law orders it to keep them. A cantonal
decree and a federal law, neither giving way in words: no rule settles the pair. -/
theorem conflict : GenuineConflict mustGive keepSecret :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: the Office counted as the 'Vlada kantona', a listed recipient. Not taken: čl. 7 of the cantonal law sets the two apart. -/
def keepSecretOfficeListed : Norm Situation Conduct :=
  { keepSecret with exceptions := { source := taxSource "čl. 3 tač. 4 (Vlada kantona)", holds := fun _ => True } :: keepSecret.exceptions }

theorem no_conflict_if_office_is_government : ¬ GenuineConflict mustGive keepSecretOfficeListed :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.mem_cons_self _ _, trivial⟩) h

/-- Control: 'sva tijela' as the bodies of the canton only. Not taken: the sentence before speaks of 'nadležnih tijela vlasti i drugih
pravnih osoba', and čl. 19 st. 3 of the law of 'svim nadležnim institucijama'. -/
def mustGiveCantonalOnly : Norm Situation Conduct :=
  { mustGive with scope := fun s => s.relevant = true ∧ s.holder = .cantonalBody }

theorem no_conflict_if_cantonal_bodies_only : ¬ GenuineConflict mustGiveCantonalOnly keepSecret := by
  intro ⟨_, ⟨ha, hb, _⟩, _⟩
  have h1 := ha.1.2
  have h2 := hb.1.1
  rw [h1] at h2
  cases h2

/-- Control: the list of recipients as open ('mogu se dati' as examples), so that giving the data to another authority breaks nothing. Not
taken: then the consent asked for 'druga lica' would be needless. -/
def keepSecretOpenList : Norm Situation Conduct := { keepSecret with deontic := .duty fun _ _ => True }

theorem no_conflict_if_list_open : ¬ GenuineConflict mustGive keepSecretOpenList :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h .give ⟨rfl, trivial⟩

end BihLaw.Findings.Bih4265CrossCheck
