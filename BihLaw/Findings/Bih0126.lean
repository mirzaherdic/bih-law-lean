import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0126 (rejected): family members of a politically exposed person: the law's closest family members are spouses and partners, parents, children and their spouses and partners (AML law čl. 4 tač. u, čl. 34 st. 5) vs the Pravilnik adds siblings, grandparents, grandchildren, in-laws and others for enhanced due diligence (Pravilnik čl. 25 st. 5)

Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (Službeni glasnik BiH 13/24) and the
Council of Ministers' Pravilnik o provođenju Zakona o sprečavanju pranja novca i finansiranja terorističkih
aktivnosti (Službeni glasnik BiH 8/26). Examined in MH-334.

The law: '"najbliži članovi porodice" lica navedenih u tač. s) i t) ovog člana su bračni i vanbračni partneri,
roditelji, djeca i njihovi bračni i vanbračni partneri' (čl. 4 tač. u); 'Mjere iz ovog člana provode se i za
najbliže članove porodice i bliske saradnike iz člana 4. tač. s) i t) ovog zakona.' (čl. 34 st. 5);
'Obveznici … mogu primijeniti pojednostavljene mjere identifikacije i praćenja klijenta samo ako su
identificirani niži nivoi rizika, adekvatnom analizom rizika koju je izvršio obveznik.' (čl. 30 st. 1); they
'nisu prihvatljive kada postoji sumnja … ili kada se primjenjuju specifični scenariji za više nivoe rizika'
(st. 2); 'Faktori na osnovu kojih se procjenjuje da li je poslovni odnos ili transakcija niskog rizika
utvrđuju se podzakonskim aktom koji donosi Vijeće ministara BiH' (st. 6); enhanced measures apply 'i u drugim
slučajevima' where a high risk exists or is identified (čl. 29 st. 2), and their 'Sadržaj i način provođenja'
are set by a bylaw of the Council of Ministers (čl. 29 st. 3). The Pravilnik: 'U svrhu provođenja mjera
pojačane identifikacije i praćenja prema politički eksponiranim licima, članovima porodice politički
eksponiranih lica smatraju se: a) roditelji i djeca …; b) bračni i vanbračni partner; c) braća i sestre;
d) djedovi, nane/nene, bake i unuci; e) punac, punica, zet i snaha; f) usvojioci i usvojenici; g) druga lica s
kojima politički eksponirano lice živi u zajedničkom domaćinstvu …' (čl. 25 st. 5); the PEP measures of čl. 23
st. 1 apply to 'članove njihovih porodica' (čl. 23 st. 6); simplified measures may not be applied 'kada postoji
obaveza provedbe pojačanih mjera identifikacije i praćenja klijenta' (čl. 29 st. 5).

Why rejected. The candidate reads čl. 30 st. 1 as a right of the obliged entity to apply simplified measures
to any client its analysis rates low, which the Pravilnik takes away for a PEP's brother
(`literal_collides`, `literal_genuine` record that reading). But 'mogu … samo ako' restricts simplified
measures; it grants no right to them. Nothing in the law forbids enhanced measures for a client outside the
statutory circle: čl. 29 st. 2 requires them 'i u drugim slučajevima', and the law leaves the low-risk factors
(čl. 30 st. 6) and the content and manner of enhanced measures (čl. 29 st. 3) to the same Council of Ministers
that wrote the Pravilnik. A bank that applies enhanced measures to the brother honours the law (no simplified
measures, the PEP measures for the statutory family where they apply) and the Pravilnik, in every situation
(`compatible`). That the Pravilnik's čl. 23 st. 6 speaks of family members 'kako su propisane članom 34.
Zakona' while čl. 25 st. 5 widens the circle is a drafting tension inside the Pravilnik; whether the
Council of Ministers may widen a term the law defines is a question of the reach of its delegation, not a
conflict of norms.

Modelling choices.
* Situation: a natural person entering a business relationship; whether they are a PEP's closest family
  member under the law, a family member under the Pravilnik, rated low risk by the obliged entity's
  analysis, and whether there is a suspicion.
* Conduct: the level of measures applied (simplified, standard, enhanced).
-/

namespace BihLaw.Findings.Bih0126

/-- A natural person entering a business relationship with an obliged entity. -/
structure Case where
  /-- A closest family member of a PEP under the law (čl. 4 tač. u). -/
  lawFamily : Bool
  /-- A family member of a PEP under the Pravilnik (čl. 25 st. 5). -/
  pravilnikFamily : Bool
  /-- The obliged entity's adequate risk analysis identified a lower risk (law čl. 30 st. 1). -/
  lowRisk : Bool
  /-- There is a suspicion of money laundering or terrorist financing (law čl. 30 st. 2). -/
  suspicion : Bool
  deriving Repr

/-- The level of identification and monitoring measures applied. -/
inductive Level where
  | simplified
  | standard
  | enhanced
  deriving Repr, DecidableEq

def zakonSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 13/24", article }

def pravilnikSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o provođenju Zakona o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 8/26", article }

/-- Law čl. 30 st. 1: "Obveznici … mogu primijeniti pojednostavljene mjere identifikacije i praćenja klijenta
samo ako su identificirani niži nivoi rizika, adekvatnom analizom rizika koju je izvršio obveznik."; st. 2:
"… nisu prihvatljive kada postoji sumnja … ili kada se primjenjuju specifični scenariji za više nivoe
rizika." (a PEP's closest family member is such a scenario, čl. 29 st. 1 tač. d)

Conditions encoded: an obliged entity entering a relationship (the type). Compliant: simplified measures only
with a lower risk identified, no suspicion and the client not in the statutory PEP family. -/
def simplifiedOnlyIfLow : Norm Case Level :=
  { source := zakonSource "čl. 30 st. 1–2"
    scope := fun _ => True
    deontic := .duty fun s c =>
      c = .simplified → s.lowRisk = true ∧ s.suspicion = false ∧ s.lawFamily = false }

/-- Law čl. 34 st. 5 with st. 2 and čl. 4 tač. u: the PEP measures (part of enhanced measures) "provode se i
za najbliže članove porodice".

Conditions encoded: the client is a closest family member under čl. 4 tač. u. Compliant: enhanced measures. -/
def pepFamilyEnhanced : Norm Case Level :=
  { source := zakonSource "čl. 34 st. 5"
    scope := fun s => s.lawFamily = true
    deontic := .duty fun _ c => c = .enhanced }

/-- Pravilnik čl. 25 st. 5 with čl. 23 st. 1, 6 and čl. 29 st. 5: enhanced (PEP) measures for the family
members it lists; no simplified measures where enhanced ones are due.

Conditions encoded: the client is a family member under čl. 25 st. 5. Compliant: enhanced measures. -/
def pravilnikFamilyEnhanced : Norm Case Level :=
  { source := pravilnikSource "čl. 25 st. 5"
    scope := fun s => s.pravilnikFamily = true
    deontic := .duty fun _ c => c = .enhanced }

/-- Law čl. 30 st. 1 read as an entitlement (the candidate's reading): with a lower risk identified, no
suspicion and outside the statutory PEP family, the obliged entity may apply simplified measures. -/
def literalPermission : Norm Case Level :=
  { source := zakonSource "čl. 30 st. 1"
    scope := fun s => s.lowRisk = true ∧ s.suspicion = false ∧ s.lawFamily = false
    deontic := .permission fun _ c => c = .simplified }

/-- A minister's brother whom the bank's analysis rates low risk. -/
def brother : Case := { lawFamily := false, pravilnikFamily := true, lowRisk := true, suspicion := false }

theorem literal_collides : Collide literalPermission pravilnikFamilyEnhanced brother :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    ⟨.simplified, rfl, fun h => Level.noConfusion h⟩⟩

/-- On that reading the collision would be genuine: a bylaw against its law, neither yielding. -/
theorem literal_genuine : GenuineConflict literalPermission pravilnikFamilyEnhanced :=
  ⟨brother, literal_collides, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Enhanced measures honour all three norms, whatever the situation. -/
theorem enhanced_honours_all (s : Case) :
    (Level.enhanced = .simplified → s.lowRisk = true ∧ s.suspicion = false ∧ s.lawFamily = false) ∧
      Level.enhanced = Level.enhanced :=
  ⟨fun h => Level.noConfusion h, rfl⟩

/-- Why rejected: in every situation enhanced measures honour the law's restriction and the Pravilnik. -/
theorem compatible (s : Case) : ¬ Collide simplifiedOnlyIfLow pravilnikFamilyEnhanced s :=
  fun ⟨_, _, h⟩ => h .enhanced ⟨fun h => Level.noConfusion h, rfl⟩

/-- Nor does the Pravilnik collide with the law's own PEP-family duty. -/
theorem compatible_pep (s : Case) : ¬ Collide pepFamilyEnhanced pravilnikFamilyEnhanced s :=
  fun ⟨_, _, h⟩ => h .enhanced ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0126
