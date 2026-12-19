-- MyDev monitoring onboarding: 45 production availability monitors.
-- Run once in the Supabase SQL Editor for the workspace project.
-- Idempotent: existing projects and monitors are left untouched.
BEGIN;
WITH targets(id,name,url,phrase,stagger) AS (
VALUES
  ('prj_hpCcLaOo8U2xOlMXqi1550n2hLmU','buspay-app','https://www.buspay.site',NULL,0),
  ('prj_P4MEAfWKFhg3H0xAiNsFq8NjYdln','tengapos','https://www.tengapos.co.zw',NULL,5),
  ('prj_sfs7OprzGuuyRQLjVT7Lwb4au3gG','my-dev-workspace','https://my-dev-workspace.vercel.app/api/health','"database":"healthy"',10),
  ('prj_cjVms9IhUhZhNPK1DWixxxR9MTZs','zim-equipment','https://zim-equipment.vercel.app',NULL,15),
  ('prj_NxJBqywiQKT8WLbgvikZKtOOxMTh','aerotrack-pro-app','https://aerotrack-pro-app.vercel.app',NULL,20),
  ('prj_6NGH5jn2BwqcBdDt1KvpLmHauWdX','epim-sv4-2-1','https://portal.motions.co.zw',NULL,25),
  ('prj_2OOFVyVJSoCYXUDolOKLVqHshsUI','tinaye-wayne-comedy','https://tinaye-wayne-comedy.vercel.app',NULL,40),
  ('prj_FX5gm1FHRRwQXkHDeeNxTV76Rt07','tinaye-wayne-tv','https://tinaye-wayne-tv.vercel.app',NULL,50),
  ('prj_2b5j5lOwZkJjA2z8LvqkxJxf2JWk','wearsportekv1','https://wearsportek.shop',NULL,55),
  ('prj_wuWWyanUqIuDcxGNcaDS40X6EWwH','e-ticket','https://www.eticket.co.zw',NULL,60),
  ('prj_PtegOy4b7npJ9qjOLHLjdncKDcNe','lazypostapp','https://www.lazypost.online',NULL,65),
  ('prj_DBx7PvMnUOGSM2vBH79ox986ru4Q','megadeals-online-shop','https://megadeals-online-shop.vercel.app',NULL,70),
  ('prj_zztQOWvga4MVdLD3AsbtslIythog','invoice-chaser17','https://invoice-chaser17.vercel.app',NULL,75),
  ('prj_DV7K4WuDD3wEr99T1c0VepBkOGjn','top-me-app','https://www.topme.co.zw/home',NULL,85),
  ('prj_0sgubstSAXmRMNpiLMcow4Z3Wjzj','zee-pay-gateway','https://www.zeepay.online',NULL,90),
  ('prj_BrM1304J8G2wRHLBUj3m3q31hwR6','carguviapp','https://carguviapp.vercel.app',NULL,100),
  ('prj_0arE2V5FxsKoxyA3GFYt52E6ROve','solablisswebsite','https://solablisswebsite.vercel.app',NULL,105),
  ('prj_bd3dgV2ToU1PR1c6WRANn0nWocOP','drpt-budget-tracker','https://www.wellspend.site',NULL,110),
  ('prj_vBrEwoYEAQ4KlEG605fScYlTycC5','motions-website','https://motions.co.zw',NULL,115),
  ('prj_a49UvQZcl2tNjf9oIrQdnTSvPeXb','jc-bot','https://jc-bot-one.vercel.app',NULL,125),
  ('prj_XKyXr27hYpF0sP8Gzl3EbjDViIrE','spineazy','https://www.spineasy.co.zw',NULL,130),
  ('prj_Kh9miXyp3O63GBcuiCYPYszygwFG','epaysmartzw','https://www.epaysmart.live',NULL,135),
  ('prj_1UP50LuGHokurOnn2tMYNFoPFdU2','eazybet','https://eazybet.vercel.app',NULL,140),
  ('prj_dpOdb1rTj2CCM1g6TTtkgNhqaEt2','quickbiz-erp','https://quickbiz-erp.vercel.app/login',NULL,145),
  ('prj_gMCyZcRTueahcqP46keBkZawHOgd','image-shrink-app','https://image-shrink-app.vercel.app',NULL,150),
  ('prj_0cB7oO2KtZCGQnlgZYXCffIHnNTh','fastgo','https://fastgo-liard.vercel.app',NULL,155),
  ('prj_SRqCdMaDPZT9Qd6Zvc2pKNwnDt7x','zim-travelmate-ai','https://zim-travelmate-ai.vercel.app',NULL,160),
  ('prj_wNeiaBHILau6ilJkixkMxcJWGyyy','laptech-shop','https://www.laptech.co.zw',NULL,170),
  ('prj_vh0W4Kjxhks2zUCJJmnz8s3Lrm9x','nailtechapp','https://nailtechapp-lac.vercel.app',NULL,175),
  ('prj_sf2gHHXFbQJvcGW9Z9hzq7ZTYmUF','ka-rent-vehicle-hire-system','https://rentacar.munya.co.zw',NULL,180),
  ('prj_dDOPE2oaSAmaJ70aiLU1M2KeX1WN','zim-visitors-insurance-gateway','https://zim-visitors-insurance-gateway.vercel.app',NULL,190),
  ('prj_XuOQVGDJ10DB1kxh7HDPwlMFIqE9','smart-pilater-kombi-pay','https://smart-pilater-kombi-pay.vercel.app',NULL,195),
  ('prj_0cQ6e7LhJA1DOHjLMqamHDkKGZrb','wifi-hotspot-management-system','https://wifi-hotspot-management-system.vercel.app',NULL,200),
  ('prj_nJh0YFRjp7Y7gIGasewHOEXrAF5t','mutapa-heritage-awards','https://mutapa-heritage-awards.vercel.app',NULL,205),
  ('prj_M1jel6VtQbtqo1LKM7gtQfLCyw3G','mufasa-shop','https://www.mufasagadgets.co.zw',NULL,210),
  ('prj_RxAyAyxnrM5UEQUPEMkBfJjVBCIB','smart-learner-lm-sx','https://smart-learner-lm-sx.vercel.app',NULL,215)
),
w AS (SELECT id FROM workspace_private.workspaces ORDER BY id LIMIT 1)
INSERT INTO workspace_private.projects (id,workspace_id,organization_id,name)
SELECT t.id,w.id,NULL,t.name FROM targets t CROSS JOIN w
ON CONFLICT (id) DO NOTHING;
WITH targets(id,name,url,phrase,stagger) AS (
VALUES
  ('prj_hpCcLaOo8U2xOlMXqi1550n2hLmU','buspay-app','https://www.buspay.site',NULL,0),
  ('prj_P4MEAfWKFhg3H0xAiNsFq8NjYdln','tengapos','https://www.tengapos.co.zw',NULL,5),
  ('prj_sfs7OprzGuuyRQLjVT7Lwb4au3gG','my-dev-workspace','https://my-dev-workspace.vercel.app/api/health','"database":"healthy"',10),
  ('prj_cjVms9IhUhZhNPK1DWixxxR9MTZs','zim-equipment','https://zim-equipment.vercel.app',NULL,15),
  ('prj_NxJBqywiQKT8WLbgvikZKtOOxMTh','aerotrack-pro-app','https://aerotrack-pro-app.vercel.app',NULL,20),
  ('prj_6NGH5jn2BwqcBdDt1KvpLmHauWdX','epim-sv4-2-1','https://portal.motions.co.zw',NULL,25),
  ('prj_2OOFVyVJSoCYXUDolOKLVqHshsUI','tinaye-wayne-comedy','https://tinaye-wayne-comedy.vercel.app',NULL,40),
  ('prj_FX5gm1FHRRwQXkHDeeNxTV76Rt07','tinaye-wayne-tv','https://tinaye-wayne-tv.vercel.app',NULL,50),
  ('prj_2b5j5lOwZkJjA2z8LvqkxJxf2JWk','wearsportekv1','https://wearsportek.shop',NULL,55),
  ('prj_wuWWyanUqIuDcxGNcaDS40X6EWwH','e-ticket','https://www.eticket.co.zw',NULL,60),
  ('prj_PtegOy4b7npJ9qjOLHLjdncKDcNe','lazypostapp','https://www.lazypost.online',NULL,65),
  ('prj_DBx7PvMnUOGSM2vBH79ox986ru4Q','megadeals-online-shop','https://megadeals-online-shop.vercel.app',NULL,70),
  ('prj_zztQOWvga4MVdLD3AsbtslIythog','invoice-chaser17','https://invoice-chaser17.vercel.app',NULL,75),
  ('prj_DV7K4WuDD3wEr99T1c0VepBkOGjn','top-me-app','https://www.topme.co.zw/home',NULL,85),
  ('prj_0sgubstSAXmRMNpiLMcow4Z3Wjzj','zee-pay-gateway','https://www.zeepay.online',NULL,90),
  ('prj_BrM1304J8G2wRHLBUj3m3q31hwR6','carguviapp','https://carguviapp.vercel.app',NULL,100),
  ('prj_0arE2V5FxsKoxyA3GFYt52E6ROve','solablisswebsite','https://solablisswebsite.vercel.app',NULL,105),
  ('prj_bd3dgV2ToU1PR1c6WRANn0nWocOP','drpt-budget-tracker','https://www.wellspend.site',NULL,110),
  ('prj_vBrEwoYEAQ4KlEG605fScYlTycC5','motions-website','https://motions.co.zw',NULL,115),
  ('prj_a49UvQZcl2tNjf9oIrQdnTSvPeXb','jc-bot','https://jc-bot-one.vercel.app',NULL,125),
  ('prj_XKyXr27hYpF0sP8Gzl3EbjDViIrE','spineazy','https://www.spineasy.co.zw',NULL,130),
  ('prj_Kh9miXyp3O63GBcuiCYPYszygwFG','epaysmartzw','https://www.epaysmart.live',NULL,135),
  ('prj_1UP50LuGHokurOnn2tMYNFoPFdU2','eazybet','https://eazybet.vercel.app',NULL,140),
  ('prj_dpOdb1rTj2CCM1g6TTtkgNhqaEt2','quickbiz-erp','https://quickbiz-erp.vercel.app/login',NULL,145),
  ('prj_gMCyZcRTueahcqP46keBkZawHOgd','image-shrink-app','https://image-shrink-app.vercel.app',NULL,150),
  ('prj_0cB7oO2KtZCGQnlgZYXCffIHnNTh','fastgo','https://fastgo-liard.vercel.app',NULL,155),
  ('prj_SRqCdMaDPZT9Qd6Zvc2pKNwnDt7x','zim-travelmate-ai','https://zim-travelmate-ai.vercel.app',NULL,160),
  ('prj_wNeiaBHILau6ilJkixkMxcJWGyyy','laptech-shop','https://www.laptech.co.zw',NULL,170),
  ('prj_vh0W4Kjxhks2zUCJJmnz8s3Lrm9x','nailtechapp','https://nailtechapp-lac.vercel.app',NULL,175),
  ('prj_sf2gHHXFbQJvcGW9Z9hzq7ZTYmUF','ka-rent-vehicle-hire-system','https://rentacar.munya.co.zw',NULL,180),
  ('prj_dDOPE2oaSAmaJ70aiLU1M2KeX1WN','zim-visitors-insurance-gateway','https://zim-visitors-insurance-gateway.vercel.app',NULL,190),
  ('prj_XuOQVGDJ10DB1kxh7HDPwlMFIqE9','smart-pilater-kombi-pay','https://smart-pilater-kombi-pay.vercel.app',NULL,195),
  ('prj_0cQ6e7LhJA1DOHjLMqamHDkKGZrb','wifi-hotspot-management-system','https://wifi-hotspot-management-system.vercel.app',NULL,200),
  ('prj_nJh0YFRjp7Y7gIGasewHOEXrAF5t','mutapa-heritage-awards','https://mutapa-heritage-awards.vercel.app',NULL,205),
  ('prj_M1jel6VtQbtqo1LKM7gtQfLCyw3G','mufasa-shop','https://www.mufasagadgets.co.zw',NULL,210),
  ('prj_RxAyAyxnrM5UEQUPEMkBfJjVBCIB','smart-learner-lm-sx','https://smart-learner-lm-sx.vercel.app',NULL,215)
)
INSERT INTO workspace_private.monitor_environments (project_id,name)
SELECT t.id,'Production' FROM targets t
ON CONFLICT DO NOTHING;
WITH targets(id,name,url,phrase,stagger) AS (
VALUES
  ('prj_hpCcLaOo8U2xOlMXqi1550n2hLmU','buspay-app','https://www.buspay.site',NULL,0),
  ('prj_P4MEAfWKFhg3H0xAiNsFq8NjYdln','tengapos','https://www.tengapos.co.zw',NULL,5),
  ('prj_sfs7OprzGuuyRQLjVT7Lwb4au3gG','my-dev-workspace','https://my-dev-workspace.vercel.app/api/health','"database":"healthy"',10),
  ('prj_cjVms9IhUhZhNPK1DWixxxR9MTZs','zim-equipment','https://zim-equipment.vercel.app',NULL,15),
  ('prj_NxJBqywiQKT8WLbgvikZKtOOxMTh','aerotrack-pro-app','https://aerotrack-pro-app.vercel.app',NULL,20),
  ('prj_6NGH5jn2BwqcBdDt1KvpLmHauWdX','epim-sv4-2-1','https://portal.motions.co.zw',NULL,25),
  ('prj_2OOFVyVJSoCYXUDolOKLVqHshsUI','tinaye-wayne-comedy','https://tinaye-wayne-comedy.vercel.app',NULL,40),
  ('prj_FX5gm1FHRRwQXkHDeeNxTV76Rt07','tinaye-wayne-tv','https://tinaye-wayne-tv.vercel.app',NULL,50),
  ('prj_2b5j5lOwZkJjA2z8LvqkxJxf2JWk','wearsportekv1','https://wearsportek.shop',NULL,55),
  ('prj_wuWWyanUqIuDcxGNcaDS40X6EWwH','e-ticket','https://www.eticket.co.zw',NULL,60),
  ('prj_PtegOy4b7npJ9qjOLHLjdncKDcNe','lazypostapp','https://www.lazypost.online',NULL,65),
  ('prj_DBx7PvMnUOGSM2vBH79ox986ru4Q','megadeals-online-shop','https://megadeals-online-shop.vercel.app',NULL,70),
  ('prj_zztQOWvga4MVdLD3AsbtslIythog','invoice-chaser17','https://invoice-chaser17.vercel.app',NULL,75),
  ('prj_DV7K4WuDD3wEr99T1c0VepBkOGjn','top-me-app','https://www.topme.co.zw/home',NULL,85),
  ('prj_0sgubstSAXmRMNpiLMcow4Z3Wjzj','zee-pay-gateway','https://www.zeepay.online',NULL,90),
  ('prj_BrM1304J8G2wRHLBUj3m3q31hwR6','carguviapp','https://carguviapp.vercel.app',NULL,100),
  ('prj_0arE2V5FxsKoxyA3GFYt52E6ROve','solablisswebsite','https://solablisswebsite.vercel.app',NULL,105),
  ('prj_bd3dgV2ToU1PR1c6WRANn0nWocOP','drpt-budget-tracker','https://www.wellspend.site',NULL,110),
  ('prj_vBrEwoYEAQ4KlEG605fScYlTycC5','motions-website','https://motions.co.zw',NULL,115),
  ('prj_a49UvQZcl2tNjf9oIrQdnTSvPeXb','jc-bot','https://jc-bot-one.vercel.app',NULL,125),
  ('prj_XKyXr27hYpF0sP8Gzl3EbjDViIrE','spineazy','https://www.spineasy.co.zw',NULL,130),
  ('prj_Kh9miXyp3O63GBcuiCYPYszygwFG','epaysmartzw','https://www.epaysmart.live',NULL,135),
  ('prj_1UP50LuGHokurOnn2tMYNFoPFdU2','eazybet','https://eazybet.vercel.app',NULL,140),
  ('prj_dpOdb1rTj2CCM1g6TTtkgNhqaEt2','quickbiz-erp','https://quickbiz-erp.vercel.app/login',NULL,145),
  ('prj_gMCyZcRTueahcqP46keBkZawHOgd','image-shrink-app','https://image-shrink-app.vercel.app',NULL,150),
  ('prj_0cB7oO2KtZCGQnlgZYXCffIHnNTh','fastgo','https://fastgo-liard.vercel.app',NULL,155),
  ('prj_SRqCdMaDPZT9Qd6Zvc2pKNwnDt7x','zim-travelmate-ai','https://zim-travelmate-ai.vercel.app',NULL,160),
  ('prj_wNeiaBHILau6ilJkixkMxcJWGyyy','laptech-shop','https://www.laptech.co.zw',NULL,170),
  ('prj_vh0W4Kjxhks2zUCJJmnz8s3Lrm9x','nailtechapp','https://nailtechapp-lac.vercel.app',NULL,175),
  ('prj_sf2gHHXFbQJvcGW9Z9hzq7ZTYmUF','ka-rent-vehicle-hire-system','https://rentacar.munya.co.zw',NULL,180),
  ('prj_dDOPE2oaSAmaJ70aiLU1M2KeX1WN','zim-visitors-insurance-gateway','https://zim-visitors-insurance-gateway.vercel.app',NULL,190),
  ('prj_XuOQVGDJ10DB1kxh7HDPwlMFIqE9','smart-pilater-kombi-pay','https://smart-pilater-kombi-pay.vercel.app',NULL,195),
  ('prj_0cQ6e7LhJA1DOHjLMqamHDkKGZrb','wifi-hotspot-management-system','https://wifi-hotspot-management-system.vercel.app',NULL,200),
  ('prj_nJh0YFRjp7Y7gIGasewHOEXrAF5t','mutapa-heritage-awards','https://mutapa-heritage-awards.vercel.app',NULL,205),
  ('prj_M1jel6VtQbtqo1LKM7gtQfLCyw3G','mufasa-shop','https://www.mufasagadgets.co.zw',NULL,210),
  ('prj_RxAyAyxnrM5UEQUPEMkBfJjVBCIB','smart-learner-lm-sx','https://smart-learner-lm-sx.vercel.app',NULL,215)
)
INSERT INTO workspace_private.monitors
  (project_id,environment,kind,name,url,expected_status,phrase,interval_seconds,timeout_seconds,failure_threshold,recovery_threshold,next_due)
SELECT t.id,'Production','availability',t.name||' production',t.url,200,t.phrase,300,10,2,1,
       clock_timestamp()+make_interval(secs=>t.stagger)
FROM targets t
WHERE NOT EXISTS (
  SELECT 1 FROM workspace_private.monitors m WHERE m.project_id=t.id AND m.environment='Production'
);
COMMIT;
