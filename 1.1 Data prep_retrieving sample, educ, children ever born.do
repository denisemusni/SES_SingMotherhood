
/*******************************************************************************************************************
The Changing Links Between Socioeconomic Status and Single Women's Entry Into Parenthood (Musni and Schnor, 2025)
********************************************************************************************************************/

/**********************************************************
DATA PREP FILE 1
April 2026
Creating a sample of women aged 14-49 from 1995 to 2015
**********************************************************/

//Directories setup 

	global famties 	`""/mnt/DEMO_FAMILYTIES/""'  					
	global schn 	`""/mnt/DEMO_SCHN/""'  
	global outpath 	`""/home/dmusni/PAPER 1 - FamTies, SES singmom/""'
	global flow 	`""/home/dmusni/PAPER 1 - Familyties/Flow Files with TMig/""' 

	
/* BOOKMARKS

	1 - all eligible women
	2 - retrieving variables from other data files
	3 - counting the number of times the woman became parent from basis file
	4 - taking childless as of 1995

*/


//Open basis file

	use "/mnt/DEMO_FAMILYTIES/t_2021_092_basis_c.dta", clear 
	

*****************************************************
**# Bookmark #1 All eligible women from 1995 to 2015
*****************************************************

	//First, select only women born from 1946 to 2001
	gen yrborn = year(dt_bth)
	drop if yrborn < 1946 
	drop if yrborn > 2001
	drop if cd_sex == 1 
	
	//saving the wide format
	save "/home/dmusni/PAPER 1 - FamTies, SES singmom/DM_women14to49_larger.dta", replace 
	compress 
	
	
*****************************************************
**# Bookmark #2 Retrieving vars**********************
*****************************************************

cd $outpath 
use DM_women14to49_larger.dta, clear 
		
	//Getting education and children ever born info from censuses
	merge 1:1 ID_DEMO_C using "/mnt/DEMO_FAMILYTIES/t_2021_092_c1991_c.dta", ///
	          keepusing(diplobt NENFAR) //diploma obtained, number of kids
	drop if _merge==2  
	drop _merge 

	merge 1:1 ID_DEMO_C using "/mnt/DEMO_FAMILYTIES/t_2021_092_c2001_c.dta", ///
	          keepusing(Q9A Q5A) //highest level of education, number of live births
	drop if _merge==2 
	drop _merge 
	
	merge 1:1 ID_DEMO_C using "/mnt/DEMO_FAMILYTIES/t_2021_092_c2011_c.dta", ///
	          keepusing(EDU) //educational attainment - Eurostat
	drop if _merge==2 
	drop _merge 
	
	//renaming variables
	rename ID_DEMO_PAR_1_C idpar1
	rename ID_DEMO_PAR_2_C idpar2 
	rename dt_bth bthdate
	rename cd_cntry_bth bthcountry 
	rename diplobt educ1991
	rename NENFAR kids1991
	rename Q9A educ2001
	rename Q5A kids2001
	rename EDU educ2011 
	
	//Recording women's deaths
	merge 1:m ID_DEMO_C using "/mnt/DEMO_FAMILYTIES/t_2021_092_tf_death_c.dta"
	drop if _merge==2 //120k died 
	drop _merge 
	rename DT_REFDATE dthdate 

		
	//tagging women in my sample
	gen womsample = 1

	order ID_DEMO_C bthdate bthcountry educ1991 educ2001 educ2011 kids1991 kids2001 dthdate ///
	      idpar1 par1educ1991 par1educ2001 par1educ2011 idpar2 par2educ1991 par2educ2001 par2educ2011 womsample
      
	//cleaning duplicates 
	bysort ID_DEMO_C: gen dup = cond(_N==1,0,_n) 
	tab dup
	br if dup>0
	drop if dup>0 //28 observations deleted 
	isid ID_DEMO_C //now ID_DEMO_C is unique
	drop dup 
      
     //saving the wide format
	cd $outpath
	save DM_women14to49_larger.dta, replace 
	
	
		
*****************************************************
**# Bookmark #3 Number of children ******************
*****************************************************

//Counting number of times woman was Parent

	//count the number of times woman was Parent 1
	cd $famties 
	use t_2021_092_basis_c.dta, clear 	
	gen yrbth = year(dt_bth)
	
	rename ID_DEMO_C idkid
	rename ID_DEMO_PAR_1_C ID_DEMO_C
	
	merge m:1 ID_DEMO_C using "/home/dmusni/PAPER 1 - FamTies, SES singmom/DM_women14to49_larger.dta", keepusing(womsample)
	
	gen mom = 1 if _merge==3 //532,850 kids with women in sample as Parent 1
	drop if _merge==2
	drop _merge womsample
	
	keep ID_DEMO_C mom yrbth 
	drop if mom==.
	
	cd $outpath 
	save DM_countpar1_larger.dta, replace
	
	
	//now as Parent 2
	cd $famties 
	use t_2021_092_basis_c.dta, clear 	
	gen yrbth = year(dt_bth)

	rename ID_DEMO_C idkid
	rename ID_DEMO_PAR_2_C ID_DEMO_C

	merge m:1 ID_DEMO_C using "/home/dmusni/PAPER 1 - FamTies, SES singmom/DM_women14to49_larger.dta", keepusing(womsample)

	gen mom = 1 if _merge==3  //3,994,959 kids with women in sample as Parent 2
	drop if _merge==2
	drop _merge womsample
	
	keep ID_DEMO_C mom yrbth 
	drop if mom==.
	
	cd $outpath 
	save DM_countpar2_larger.dta, replace


//Append and count the total times the woman was parent

	cd $outpath 
	use DM_countpar1_larger.dta, clear 
	append using DM_countpar2_larger.dta
	
	//first birth -- note that this pertains to first birth in the BASIS. It is possible that some births occured beyond our available data.
	bysort ID_DEMO_C (yrbth): gen firstbirth = 1 if _n==1
	replace firstbirth = yrbth if firstbirth==1
	
	//total number of kids
	egen totalkids = total(mom == 1), by(ID_DEMO_C)
		
	//I keep only the first observation
	bysort ID_DEMO_C (yrbth): keep if _n == 1
	drop mom yrbth
	
	//Merge with sample
	merge 1:1 ID_DEMO_C using DM_women14to49_larger.dta, ///
	keepusing (bthdate bthcountry educ1991 educ2001 educ2011 kids1991 kids2001 dthdate ///
        idpar1 par1educ1991 par1educ2001 par1educ2011 idpar2 par2educ1991 par2educ2001 par2educ2011 womsample)
	drop _merge 
	
order ID_DEMO_C bthdate bthcountry educ1991 educ2001 educ2011 kids1991 kids2001 totalkids firstbirth dthdate ///
      idpar1 par1educ1991 par1educ2001 par1educ2011 idpar2 par2educ1991 par2educ2001 par2educ2011 womsample
	
	
//Note: kids2001 should match totalkids. If not, then there was a birth that was not captured by the basis -- might be because the child died and was not registered, but mentioned by respondent in the census.

	//Number of kids 
	replace kids1991 = "" if kids1991 == "99"
	destring kids1991, replace 
	replace kids2001 = "" if kids2001 == "ZZ"
	destring kids2001, replace 
	numlabel, add
	
	gen matchkids = kids2001==totalkids 
	
	cd $outpath 
	save DM_women14to49_larger.dta, replace 
	
	
*****************************************************
**# Bookmark #4 Chless in 1995 **********************
*****************************************************
	
	cd $outpath
	use DM_women14to49_larger.dta, clear 

	//Cohort
	gen yrborn = year(bthdate)
	
	//Cut - those with children born in 1994
	drop if firstbirth<1995 & firstbirth!=.
	
	//Cut - those with child as of 1991
	drop if kids1991 > 0 & kids1991!=.
	
	cd $outpath
	save DM_chless95_larger.dta, replace 
	
	//New sample: women who are childless in 1995, and those who turn 14 in 1996 (born 1982)


	
	

	
