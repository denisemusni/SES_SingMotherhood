
/*******************************************************************************************************************
The Changing Links Between Socioeconomic Status and Single Women's Entry Into Parenthood (Musni and Schnor, 2025)
********************************************************************************************************************/

/*********************************************************
DATA PREP FILE 6
April 2026
Merging all intermediate files created so far
*********************************************************/


forvalues com = 1995/2015 {
	
	cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Data Files for Analysis/"

	//Start with base file -- childless women in 1995
	use "/home/dmusni/PAPER 1 - FamTies, SES singmom/DM_chless95_larger.dta", clear


	//Generate year and expected age in the year, drop if not in age range
	gen yr = `com'						//ADJUST TO YR
	gen ageyr = yr-yrborn
	drop if ageyr < 14
	drop if ageyr > 49


	//Drop if firstbirth is <YR
	drop if (firstbirth < (`com'-1)	& firstbirth!=.)	//ADJUST TO YR 
	//we include births in prev year to track partnership transitions (visual purpose)


	//Merge with partnership
	merge 1:1 ID_DEMO_C using "/home/dmusni/PAPER 1 - FamTies, SES singmom/Partnership Files/DM_widewomenpartner`com'_larger.dta"  //ADJUST TO YR
	drop if _merge==2
	drop _merge 


	//Merge with births
	merge 1:1 ID_DEMO_C using "/home/dmusni/PAPER 1 - FamTies, SES singmom/Births/DM_births`com'_larger.dta"	//ADJUST TO YR
	drop if _merge==2
	drop _merge 


	//Merge with residence 
	merge 1:1 ID_DEMO_C using "/home/dmusni/PAPER 1 - FamTies, SES singmom/Residence/DM_residence`com'_larger.dta"	//ADJUST TO YR
	drop if _merge==2
	drop _merge 


	//Keep only selected variables 
	drop form_couple end_couple date_partner date_end date_diss datedeath_partner year ID_DEMO_PTNR_C MS_AGE ///
		 codernPNM couple death_partner ID_DEMO_PTNR_C_t ID_DEMO_PTNR_C_t1 ///
	     codernPNM_t codernPNM_t1 dup missform missdiss mform mdiss childid childbthdate coparent mbrth ///
		 womtmig* womarriv* womdep* p1tmig* p1dep* p1arriv* p2tmig* p2dep* p2arriv* ///
		 womrest womrest1 womdatemig p1rest p1rest1 p1datemig p2rest p2rest1 p2datemig couple_t couple_t1 idpart_t idpart_t1


	//Long format
	reshape long partstat idpart /// partner
			idchild idcopar bdaykid /// birth
		womres p1res p2res proximity, ///residence 
		i(ID_DEMO_C) j(month)
			
	format bdaykid %td
	compress 

	gen monthyr = ym(yr, month)
	format monthyr %tm
	order ID_DEMO_C monthyr yr month


	//Tagging first births 
	gen tagfbth = 1 if firstbirth==yr & idchild!=""
	replace tagfbth = 0 if firstbirth!=yr & idchild!=""     
	tab tagfbth //firstbirths
	egen fbthinyr = max(tagfbth), by(ID_DEMO_C)		//tags women who had a first birth in the year


	//Identifyingwomen who were single at first birth
	gen singmom = 1 if idchild!="" & partstat==0 & tagfbth==1   //first birth, unpartnered
	replace singmom = 0 if idchild!="" & partstat==1 & tagfbth==1 //first birth, partnered 
	replace singmom = 99 if idchild!="" & partstat==. & tagfbth==1 //first birth, partner status unknown
	//Correction: if the couple lives in same HH at yrstart and yrend but wasn't captured by resbiog code
	replace singmom = 0 if idchild!="" & (partstat==0 | partstat==.) & cohabstart==1 & cohabnext==1    //if tagged as singmom but in fact always lived with father of child 
	tab singmom
	egen singmomyr = max(singmom), by(ID_DEMO_C)


	//Visual inspection 
	*br ID_DEMO_C kids1991 kids2001 totalkids firstbirth ageyr partstat idpart month womres p1res p2res proximity singmom tagfbth cohabstart cohabnext idchild idcopar bdaykid


	//Tag unique 
	bysort ID_DEMO_C (monthyr): gen unique = 1 if _n == _N


	//Missing partnership and proximity 
	tab1 partstat proximity, m


	//Save file
	save DM_combinedfile`com'_larger.dta, replace 
	}


//FINAL GIANT FILE

cd "/home/dmusni/PAPER 1 - FamTies, SES singmom/Data Files for Analysis/"
use DM_combinedfile1995_larger.dta 

forvalues val = 1996/2015 {
	append using DM_combinedfile`val'_larger.dta

	}

save DM_finalfile_larger.dta, replace 


//appreciate your work :)  
