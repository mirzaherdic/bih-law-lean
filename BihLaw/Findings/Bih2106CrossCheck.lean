import BihLaw.Defeasible

/-!
# BIH-2106, cross-check (MH-1852)

Second, independent formalization, written from the claim and the articles in `corpus/` only.

The decree on subsidies (Uredba) čl. 8 bars every child in whose household someone owns a company or runs a craft. The
preschool law čl. 58 tač. c has the Ministry for labour and social policy co-finance part of the costs of children with
special needs, 'saglasno' the social protection law, whose čl. 162 st. 2 names families of children with disabilities.
-/

namespace BihLaw.Findings.Bih2106CrossCheck

/-- A child in a kindergarten in Kanton Sarajevo, for whom a request has been duly made. -/
structure Child where
  ageMonths : Nat
  inPrimarySchool : Bool
  /-- The kindergarten is registered in Kanton Sarajevo (Uredba čl. 2 st. 1). -/
  kindergartenInKS : Bool
  /-- 'djeca sa posebnim potrebama' (preschool law čl. 58 tač. c) -/
  specialNeeds : Bool
  /-- 'djeca sa invaliditetom' (social protection law čl. 162 st. 2, Uredba čl. 5 tač. e) -/
  disability : Bool
  /-- Social protection law čl. 6: rights only for citizens of Bosnia and Herzegovina. -/
  citizenBiH : Bool
  /-- Social protection law čl. 7 st. 1: months of residence in the canton before the request ('najmanje godinu dana'). -/
  residenceMonths : Nat
  /-- Social protection law čl. 7 st. 2: resident on 30. 4. 1992 and a recognised returnee. -/
  returnee : Bool
  /-- Social protection law čl. 8: the same right is already enjoyed under other rules. -/
  sameRightElsewhere : Bool
  /-- A household member owns a company. -/
  ownsCompany : Bool
  /-- That company is 'u postupku stečaja ili likvidacije'. -/
  companyInsolvent : Bool
  /-- A household member 'ima registrovanu obrtničku ili srodnu djelatnost'. -/
  runsCraft : Bool

/-- The percentage of the price of the stay the Ministry pays for the child. -/
abbrev Share := Nat

/-- Uredba čl. 8: 'Pravo na subvencioniranje boravka ne može ostvariti dijete u čijem domaćinstvu je jedan ili više
članova zajedničkog domaćinstva vlasnik privrednog društva ili ima registrovanu obrtničku ili srodnu djelatnost, osim
ako je privredno društvo u postupku stečaja ili likvidacije.' The saving clause concerns the company only. A subsidy is
'potpuno ili djelimično oslobađanje od plaćanja' (čl. 2 st. 3), paid by the Ministry (čl. 14 st. 3). The bar takes in
the children of čl. 5, tač. e) 'djeca sa invaliditetom' included. -/
def ownersBarred : Norm Child Share where
  source :=
    { jurisdiction := .canton "Sarajevo"
      rank := .bylaw
      act := "Uredba o subvencioniranju boravka djece u predškolskim ustanovama na području Kantona Sarajevo"
      gazette := "Službene novine Kantona Sarajevo 9/20, 16/21, 22/22, 46/22, 46/23"
      article := "čl. 8" }
  scope s := s.kindergartenInKS = true ∧ s.inPrimarySchool = false ∧
    ((s.ownsCompany = true ∧ s.companyInsolvent = false) ∨ s.runsCraft = true)
  deontic := .duty fun _ c => c = 0

/-- Preschool law čl. 58 tač. c: 'Ministarstvo za rad socijalnu politiku raseljena lica i izbjeglice Kantona Sarajevo,
saglasno Zakonu o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom sufinansira dio
troškova za: … c) djecu sa posebnim potrebama'. Children: čl. 1 st. 1. 'Saglasno' is read as taking in that law's own
conditions: čl. 6 (citizenship), čl. 7 (a year's residence, or returnees), čl. 8 (not the same right twice) and čl. 162
st. 2 ('djece sa invaliditetom'). None of them concerns the household's business; where that law wants such a bar it
writes it (čl. 22, permanent cash assistance only). 'Dio troškova': more than nothing; čl. 162 st. 2 may bring it to all. -/
def ministryCoFinances : Norm Child Share where
  source :=
    { jurisdiction := .canton "Sarajevo"
      rank := .law
      act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo"
      gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22"
      article := "čl. 58 tač. c" }
  scope s := 6 ≤ s.ageMonths ∧ s.inPrimarySchool = false ∧ s.kindergartenInKS = true ∧ s.specialNeeds = true ∧
    s.disability = true ∧ s.citizenBiH = true ∧ (12 ≤ s.residenceMonths ∨ s.returnee = true) ∧
    s.sameRightElsewhere = false
  deontic := .duty fun _ c => 0 < c

/-- State framework law čl. 44 tač. b: 'Nadležno tijelo za socijalnu zaštitu, u skladu s odgovarajućim zakonima …
kantona …, sufinansira dio troškova za: … b) djecu s posebnim potrebama'. The canton's laws give the same conditions. -/
def frameworkCoFinances : Norm Child Share :=
  { ministryCoFinances with
    source :=
      { jurisdiction := .state
        rank := .law
        act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
        gazette := "Službeni glasnik BiH 88/07"
        article := "čl. 44 tač. b" } }

/-- A four-year-old with a disability and special needs, a citizen living in Sarajevo since birth, whose father runs a
registered craft. -/
def witness : Child where
  ageMonths := 48
  inPrimarySchool := false
  kindergartenInKS := true
  specialNeeds := true
  disability := true
  citizenBiH := true
  residenceMonths := 48
  returnee := false
  sameRightElsewhere := false
  ownsCompany := false
  companyInsolvent := false
  runsCraft := true

theorem collide : Collide ownersBarred ministryCoFinances witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · simp [ownersBarred, witness]
  · simp [ministryCoFinances, witness]
  · rintro c ⟨h0, hpos⟩
    exact absurd h0 (Nat.pos_iff_ne_zero.mp hpos)

/-- **The conflict.** For the witness the decree allows no subsidy at all, while the law has the Ministry bear part of
the costs. A bylaw against a law: nothing settles it. -/
theorem conflict : GenuineConflict ownersBarred ministryCoFinances :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same against the state framework law. -/
theorem conflict_framework : GenuineConflict ownersBarred frameworkCoFinances :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The other reading of social protection law čl. 164 ('Visinu subvencije smještaja djeteta u predškolsku ustanovu, te
prava porodica koje smještaju više od jednog djetata kao i druge kriterije utvrdit će Vlada Kantona svojim propisom'):
if 'druge kriterije' let the Government shut out whole families, also those of čl. 162 st. 2, then the duty 'saglasno'
that law ends where čl. 8 of the decree begins. -/
def ministryCoFinancesIfCriteriaExclude : Norm Child Share :=
  { ministryCoFinances with
    exceptions := [{
      source :=
        { jurisdiction := .canton "Sarajevo"
          rank := .law
          act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
          gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25"
          article := "čl. 164" }
      holds := ownersBarred.scope }] }

/-- Control: on that reading nothing collides, so the finding rests on čl. 164 not reaching so far. -/
theorem no_conflict_if_criteria_exclude :
    ¬ GenuineConflict ownersBarred ministryCoFinancesIfCriteriaExclude := by
  rintro ⟨s, ⟨ha, hb, _⟩, _⟩
  exact hb.2 _ (List.mem_singleton.mpr rfl) ha.1

end BihLaw.Findings.Bih2106CrossCheck
