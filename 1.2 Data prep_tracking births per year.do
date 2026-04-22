
/*******************************************************************************************************************
The Changing Links Between Socioeconomic Status and Single Women's Entry Into Parenthood (Musni and Schnor, 2025)
********************************************************************************************************************/

/*********************************************************
DATA PREP FILE 2
April 2026
Creating yearly datasets of births to women per year 
according to the birthdates of her registered children
*********************************************************/


//Directories setup 

	global famties 	`""/mnt/DEMO_FAMILYTIES/""'  					
	global inpath 	`""/home/dmusni/PAPER 1 - FamTies, SES singmom/""'   
	global outpath 	`""/home/dmusni/PAPER 1 - FamTies, SES singmom/Births/""' 


//Save a local copy of births from 1995 to 2015 using the basis file - wide 
	
	forvalues b = 1995/2015 {
	
		local bc = `b'+1
		
		cd $famties 
		use t_2021_092_basis_c.dta, clear 
		
		//saving a copy now for safety
		cd $outpath
		save DM_births`b'_larger.dta, replace 
		
		//keep year of birth of interest
		gen yrborn = year(dt_bth)
		keep if yrborn==`b'
		
		//dropping kids with no registered parents
		gen nopar = 1 if ID_DEMO_PAR_1_C=="" & ID_DEMO_PAR_2_C==""
		drop if nopar==1
		drop nopar
		
		//for multiple births -- keep only 1 record
		sort dt_bth ID_DEMO_PAR_1_C ID_DEMO_PAR_2_C
		by dt_bth ID_DEMO_PAR_1_C ID_DEMO_PAR_2_C: gen multi = cond(_N==1,0,_n)
		drop if multi>1
		drop multi

		//merging with women sample - woman as Parent 1
		rename ID_DEMO_C idkid
		rename ID_DEMO_PAR_1_C ID_DEMO_C
		merge m:1 ID_DEMO_C using "/home/dmusni/PAPER 1 - FamTies, SES singmom/DM_women14to49_larger.dta", keepusing(womsample)
		gen mom1 = 1 if _merge==3 
		drop if _merge==2
		drop _merge womsample
		
		//woman as Parent 2
		rename ID_DEMO_C idpar1 
		rename ID_DEMO_PAR_2_C ID_DEMO_C 
		merge m:1 ID_DEMO_C using "/home/dmusni/PAPER 1 - FamTies, SES singmom/DM_women14to49_larger.dta", keepusing(womsample)
		gen mom2 = 1 if _merge==3 
		drop if _merge==2
		drop _merge womsample
		
		//keep moms
		keep if mom1 == 1 | mom2 == 1

		//make woman the ID_DEMO_C 
		rename ID_DEMO_C idpar2
		gen ID_DEMO_C = idpar1 if mom1==1
		replace ID_DEMO_C = idpar2 if mom2==1 & ID_DEMO_C==""
		
		//checking duplicates -- note: multiple births in 1 year possible!
		bysort ID_DEMO_C: gen dup = cond(_N==1,0,_n)
		tab dup
		drop dup
		
		//making variable for coparent 
		gen coparent = idpar2 if ID_DEMO_C==idpar1 & idpar2!=""
		replace coparent = idpar1 if ID_DEMO_C==idpar2 & idpar1!=""
		
		//do mom and coparent live in the same HH at start of year?
			
			//Mom's HH in t
				merge m:1 ID_DEMO_C using "/mnt/DEMO_SCHN/Household_var`b'_FAMILYTIES.dta", keepusing(ID_HH_C)
				rename ID_HH_C hhmom_t  
				drop if _merge==2 
				drop _merge 
			//Mom's HH in t1
				merge m:1 ID_DEMO_C using "/mnt/DEMO_SCHN/Household_var`bc'_FAMILYTIES.dta", keepusing(ID_HH_C)
				rename ID_HH_C hhmom_t1  
				drop if _merge==2 
				drop _merge 
			//Coparent as ego 
				rename ID_DEMO_C idmom
				rename coparent ID_DEMO_C
			//Coparent HH in t
				merge m:1 ID_DEMO_C using "/mnt/DEMO_SCHN/Household_var`b'_FAMILYTIES.dta", keepusing(ID_HH_C)
				rename ID_HH_C hhcop_t  
				drop if _merge==2 
				drop _merge 
			//Coparent HH in t1
				merge m:1 ID_DEMO_C using "/mnt/DEMO_SCHN/Household_var`bc'_FAMILYTIES.dta", keepusing(ID_HH_C)
				rename ID_HH_C hhcop_t1  
				drop if _merge==2 
				drop _merge 
			//back to original variables
				rename ID_DEMO_C coparent 
				rename idmom ID_DEMO_C 
			//cohab vars 
				gen cohabstart = 1 if hhmom_t==hhcop_t & hhmom_t!="" & hhcop_t!=""
				gen cohabnext = 1 if hhmom_t1==hhcop_t1 & hhmom_t1!="" & hhcop_t1!=""
		
		//monthly format -- wide
		keep ID_DEMO_C idkid dt_bth cd_cntry_bth cd_refnis_bth coparent yrborn cohabstart cohabnext
		order ID_DEMO_C idkid dt_bth cd_cntry_bth cd_refnis_bth coparent cohabstart cohabnext yrborn 
		gen mbrth = month(dt_bth)
	
		forvalues x = 1/12 {
			gen idchild`x' = idkid if `x'==mbrth 
			gen idcopar`x' = coparent if `x'==mbrth 
			gen bdaykid`x' = dt_bth if `x'==mbrth 
		}
	
		//assigning other births to the same woman to the first line. NOTE: works if there are max 2 births per yr
		forvalues x = 1/12 {
			bysort ID_DEMO_C: replace idchild`x' = idchild`x'[_n+1] if idchild`x'==""
			bysort ID_DEMO_C: replace idcopar`x' = idcopar`x'[_n+1] if idcopar`x'==""
			bysort ID_DEMO_C: replace bdaykid`x' = bdaykid`x'[_n+1] if bdaykid`x'==.
			}
	
		//dropping duplicates for ID_DEMO_C (woman's id) because we already assigned other births to the first observation
		bysort ID_DEMO_C: gen dup = cond(_N==1,0,_n)
		drop if dup>1
	
		isid ID_DEMO_C //now we have one line per woman
		
		//final renaming 
		rename idkid childid
		rename dt_bth childbthdate
		rename cd_cntry_bth childbthcountry
		rename cd_refnis_bth childbthrefnis 
		
		//saving 
		cd $outpath
		save DM_births`b'_larger.dta, replace 
	}

	
 
/* 

Why could there be more than 1 birth to a woman per year?
	
1. Very closely spaced births. Difference of about 9 months between the births.
	
2. Maybe an error in coding: 2 births with a difference of <9 months, same father, different ID of child. 
   Or maybe the children have different birth parents, but woman was registered as a legal parent. Adoption after birth of child??
	
3. Multiple births that were not deleted: same father, same birthdate. This would also be remedied by the loop where only one birth per month is kept, if the field above is not empty, no replacement.
	
*/
	



