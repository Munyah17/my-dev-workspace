-- MyDev monitoring sync: Vercel projects matched to their linked GitHub repos.
-- Run once in the Supabase SQL Editor for the workspace project.
-- Idempotent: safe to re-run. Attaches repositories to existing projects,
-- refreshes stale monitor URLs, and removes ignored/duplicate apps.
BEGIN;
ALTER TABLE workspace_private.projects ADD COLUMN IF NOT EXISTS repository text;
WITH targets(id,name,url,phrase,repository,stagger) AS (
VALUES
  ('prj_hpCcLaOo8U2xOlMXqi1550n2hLmU','buspay-app','https://www.buspay.site',NULL,'Munyah17/BussPay-App',0),
  ('prj_P4MEAfWKFhg3H0xAiNsFq8NjYdln','tengapos','https://www.tengapos.co.zw',NULL,'Munyah17/tengaPOS',5),
  ('prj_TenderBillHmV4xK9pQw2sN8uJ','tender-bill','https://tender-bill-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/TenderBill',7),
  ('prj_sfs7OprzGuuyRQLjVT7Lwb4au3gG','my-dev-workspace','https://my-dev-workspace.vercel.app/api/health','"database":"healthy"','Munyah17/my-dev-workspace',10),
  ('prj_cjVms9IhUhZhNPK1DWixxxR9MTZs','zim-equipment','https://zim-equipment-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/ZimEquipment',15),
  ('prj_NxJBqywiQKT8WLbgvikZKtOOxMTh','aerotrack-pro-app','https://aerotrack-pro-app-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/AeroTrackPro',20),
  ('prj_6NGH5jn2BwqcBdDt1KvpLmHauWdX','epim-sv4-2-1','https://portal.motions.co.zw',NULL,'Munyah17/EPIMSv4.2.1',25),
  ('prj_2OOFVyVJSoCYXUDolOKLVqHshsUI','tinaye-wayne-comedy','https://tinaye-wayne-comedy-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Tinaye-Wayne-Comedy',40),
  ('prj_FX5gm1FHRRwQXkHDeeNxTV76Rt07','tinaye-wayne-tv','https://tinaye-wayne-tv-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Tinaye-Wayne-Comedy',50),
  ('prj_2b5j5lOwZkJjA2z8LvqkxJxf2JWk','wearsportekv1','https://wearsportek.shop',NULL,'Munyah17/wearsportekv1',55),
  ('prj_wuWWyanUqIuDcxGNcaDS40X6EWwH','e-ticket','https://www.eticket.co.zw',NULL,'Munyah17/eTicketZW09',60),
  ('prj_PtegOy4b7npJ9qjOLHLjdncKDcNe','lazypostapp','https://lazypostapp.vercel.app',NULL,'Munyah17/lazypostapp',65),
  ('prj_DBx7PvMnUOGSM2vBH79ox986ru4Q','megadeals-online-shop','https://megadeals-online-shop-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Megadeals-Online-Shop',70),
  ('prj_zztQOWvga4MVdLD3AsbtslIythog','invoice-chaser17','https://invoice-chaser17-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/InvoiceChaser17',75),
  ('prj_DV7K4WuDD3wEr99T1c0VepBkOGjn','top-me-app','https://www.topme.co.zw/home',NULL,'Munyah17/TopMeApp',85),
  ('prj_0sgubstSAXmRMNpiLMcow4Z3Wjzj','zee-pay-gateway','https://www.zeepay.online',NULL,'Munyah17/ZeePay-Gateway',90),
  ('prj_BrM1304J8G2wRHLBUj3m3q31hwR6','carguviapp','https://carguviapp-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/carguviapp',100),
  ('prj_0arE2V5FxsKoxyA3GFYt52E6ROve','solablisswebsite','https://solablisswebsite-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/solablisswebsite',105),
  ('prj_bd3dgV2ToU1PR1c6WRANn0nWocOP','drpt-budget-tracker','https://www.wellspend.site',NULL,'Munyah17/drpt-budget-tracker',110),
  ('prj_vBrEwoYEAQ4KlEG605fScYlTycC5','motions-website','https://motions.co.zw',NULL,'Munyah17/motions-website',115),
  ('prj_a49UvQZcl2tNjf9oIrQdnTSvPeXb','jc-bot','https://jc-bot-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/JC-Bot',125),
  ('prj_XKyXr27hYpF0sP8Gzl3EbjDViIrE','spineazy','https://spineazy-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Spineazy-Official',130),
  ('prj_Kh9miXyp3O63GBcuiCYPYszygwFG','epaysmartzw','https://www.epaysmart.live',NULL,'Munyah17/ePay-Smart-Live',135),
  ('prj_1UP50LuGHokurOnn2tMYNFoPFdU2','eazybet','https://www.eazybet.co.zw',NULL,'Munyah17/EazybetFL',140),
  ('prj_gMCyZcRTueahcqP46keBkZawHOgd','image-shrink-app','https://image-shrink-app-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/ImageShrink-App',150),
  ('prj_0cB7oO2KtZCGQnlgZYXCffIHnNTh','fastgo','https://fastgo-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/FastGo',155),
  ('prj_SRqCdMaDPZT9Qd6Zvc2pKNwnDt7x','zim-travelmate-ai','https://zim-travelmate-ai-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/ZimVisitorsInsuranceGateway',160),
  ('prj_wNeiaBHILau6ilJkixkMxcJWGyyy','laptech-shop','https://www.laptech.co.zw',NULL,'Munyah17/LapTech-App',170),
  ('prj_vh0W4Kjxhks2zUCJJmnz8s3Lrm9x','nailtechapp','https://nailtechapp-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/nailtechapp',175),
  ('prj_sf2gHHXFbQJvcGW9Z9hzq7ZTYmUF','ka-rent-vehicle-hire-system','https://rentacar.munya.co.zw',NULL,'Munyah17/KaRent-Vehicle-Hire-System',180),
  ('prj_dDOPE2oaSAmaJ70aiLU1M2KeX1WN','zim-visitors-insurance-gateway','https://zim-visitors-insurance-gateway-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/ZimVisitorsInsuranceGateway',190),
  ('prj_XuOQVGDJ10DB1kxh7HDPwlMFIqE9','smart-pilater-kombi-pay','https://smart-pilater-kombi-pay-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/SmartPilater',195),
  ('prj_0cQ6e7LhJA1DOHjLMqamHDkKGZrb','wifi-hotspot-management-system','https://wifi-hotspot-management-system-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Wifi-Hotspot-Management-System',200),
  ('prj_nJh0YFRjp7Y7gIGasewHOEXrAF5t','mutapa-heritage-awards','https://mutapa-heritage-awards-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Mutapa-Heritage-Awards',205),
  ('prj_M1jel6VtQbtqo1LKM7gtQfLCyw3G','mufasa-shop','https://www.mufasagadgets.co.zw',NULL,'Munyah17/MufasaShop',210),
  ('prj_RxAyAyxnrM5UEQUPEMkBfJjVBCIB','smart-learner-lm-sx','https://smart-learner-lm-sx-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/SmartLearnerLMSx',215)
),
w AS (SELECT id FROM workspace_private.workspaces ORDER BY id LIMIT 1)
INSERT INTO workspace_private.projects (id,workspace_id,organization_id,name,repository)
SELECT t.id,w.id,NULL,t.name,t.repository FROM targets t CROSS JOIN w
ON CONFLICT (id) DO UPDATE SET name=EXCLUDED.name, repository=EXCLUDED.repository;
WITH targets(id,name,url,phrase,repository,stagger) AS (
VALUES
  ('prj_hpCcLaOo8U2xOlMXqi1550n2hLmU','buspay-app','https://www.buspay.site',NULL,'Munyah17/BussPay-App',0),
  ('prj_P4MEAfWKFhg3H0xAiNsFq8NjYdln','tengapos','https://www.tengapos.co.zw',NULL,'Munyah17/tengaPOS',5),
  ('prj_TenderBillHmV4xK9pQw2sN8uJ','tender-bill','https://tender-bill-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/TenderBill',7),
  ('prj_sfs7OprzGuuyRQLjVT7Lwb4au3gG','my-dev-workspace','https://my-dev-workspace.vercel.app/api/health','"database":"healthy"','Munyah17/my-dev-workspace',10),
  ('prj_cjVms9IhUhZhNPK1DWixxxR9MTZs','zim-equipment','https://zim-equipment-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/ZimEquipment',15),
  ('prj_NxJBqywiQKT8WLbgvikZKtOOxMTh','aerotrack-pro-app','https://aerotrack-pro-app-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/AeroTrackPro',20),
  ('prj_6NGH5jn2BwqcBdDt1KvpLmHauWdX','epim-sv4-2-1','https://portal.motions.co.zw',NULL,'Munyah17/EPIMSv4.2.1',25),
  ('prj_2OOFVyVJSoCYXUDolOKLVqHshsUI','tinaye-wayne-comedy','https://tinaye-wayne-comedy-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Tinaye-Wayne-Comedy',40),
  ('prj_FX5gm1FHRRwQXkHDeeNxTV76Rt07','tinaye-wayne-tv','https://tinaye-wayne-tv-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Tinaye-Wayne-Comedy',50),
  ('prj_2b5j5lOwZkJjA2z8LvqkxJxf2JWk','wearsportekv1','https://wearsportek.shop',NULL,'Munyah17/wearsportekv1',55),
  ('prj_wuWWyanUqIuDcxGNcaDS40X6EWwH','e-ticket','https://www.eticket.co.zw',NULL,'Munyah17/eTicketZW09',60),
  ('prj_PtegOy4b7npJ9qjOLHLjdncKDcNe','lazypostapp','https://lazypostapp.vercel.app',NULL,'Munyah17/lazypostapp',65),
  ('prj_DBx7PvMnUOGSM2vBH79ox986ru4Q','megadeals-online-shop','https://megadeals-online-shop-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Megadeals-Online-Shop',70),
  ('prj_zztQOWvga4MVdLD3AsbtslIythog','invoice-chaser17','https://invoice-chaser17-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/InvoiceChaser17',75),
  ('prj_DV7K4WuDD3wEr99T1c0VepBkOGjn','top-me-app','https://www.topme.co.zw/home',NULL,'Munyah17/TopMeApp',85),
  ('prj_0sgubstSAXmRMNpiLMcow4Z3Wjzj','zee-pay-gateway','https://www.zeepay.online',NULL,'Munyah17/ZeePay-Gateway',90),
  ('prj_BrM1304J8G2wRHLBUj3m3q31hwR6','carguviapp','https://carguviapp-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/carguviapp',100),
  ('prj_0arE2V5FxsKoxyA3GFYt52E6ROve','solablisswebsite','https://solablisswebsite-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/solablisswebsite',105),
  ('prj_bd3dgV2ToU1PR1c6WRANn0nWocOP','drpt-budget-tracker','https://www.wellspend.site',NULL,'Munyah17/drpt-budget-tracker',110),
  ('prj_vBrEwoYEAQ4KlEG605fScYlTycC5','motions-website','https://motions.co.zw',NULL,'Munyah17/motions-website',115),
  ('prj_a49UvQZcl2tNjf9oIrQdnTSvPeXb','jc-bot','https://jc-bot-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/JC-Bot',125),
  ('prj_XKyXr27hYpF0sP8Gzl3EbjDViIrE','spineazy','https://spineazy-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Spineazy-Official',130),
  ('prj_Kh9miXyp3O63GBcuiCYPYszygwFG','epaysmartzw','https://www.epaysmart.live',NULL,'Munyah17/ePay-Smart-Live',135),
  ('prj_1UP50LuGHokurOnn2tMYNFoPFdU2','eazybet','https://www.eazybet.co.zw',NULL,'Munyah17/EazybetFL',140),
  ('prj_gMCyZcRTueahcqP46keBkZawHOgd','image-shrink-app','https://image-shrink-app-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/ImageShrink-App',150),
  ('prj_0cB7oO2KtZCGQnlgZYXCffIHnNTh','fastgo','https://fastgo-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/FastGo',155),
  ('prj_SRqCdMaDPZT9Qd6Zvc2pKNwnDt7x','zim-travelmate-ai','https://zim-travelmate-ai-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/ZimVisitorsInsuranceGateway',160),
  ('prj_wNeiaBHILau6ilJkixkMxcJWGyyy','laptech-shop','https://www.laptech.co.zw',NULL,'Munyah17/LapTech-App',170),
  ('prj_vh0W4Kjxhks2zUCJJmnz8s3Lrm9x','nailtechapp','https://nailtechapp-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/nailtechapp',175),
  ('prj_sf2gHHXFbQJvcGW9Z9hzq7ZTYmUF','ka-rent-vehicle-hire-system','https://rentacar.munya.co.zw',NULL,'Munyah17/KaRent-Vehicle-Hire-System',180),
  ('prj_dDOPE2oaSAmaJ70aiLU1M2KeX1WN','zim-visitors-insurance-gateway','https://zim-visitors-insurance-gateway-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/ZimVisitorsInsuranceGateway',190),
  ('prj_XuOQVGDJ10DB1kxh7HDPwlMFIqE9','smart-pilater-kombi-pay','https://smart-pilater-kombi-pay-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/SmartPilater',195),
  ('prj_0cQ6e7LhJA1DOHjLMqamHDkKGZrb','wifi-hotspot-management-system','https://wifi-hotspot-management-system-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Wifi-Hotspot-Management-System',200),
  ('prj_nJh0YFRjp7Y7gIGasewHOEXrAF5t','mutapa-heritage-awards','https://mutapa-heritage-awards-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Mutapa-Heritage-Awards',205),
  ('prj_M1jel6VtQbtqo1LKM7gtQfLCyw3G','mufasa-shop','https://www.mufasagadgets.co.zw',NULL,'Munyah17/MufasaShop',210),
  ('prj_RxAyAyxnrM5UEQUPEMkBfJjVBCIB','smart-learner-lm-sx','https://smart-learner-lm-sx-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/SmartLearnerLMSx',215)
)
INSERT INTO workspace_private.monitor_environments (project_id,name)
SELECT t.id,'Production' FROM targets t
ON CONFLICT DO NOTHING;
WITH targets(id,name,url,phrase,repository,stagger) AS (
VALUES
  ('prj_hpCcLaOo8U2xOlMXqi1550n2hLmU','buspay-app','https://www.buspay.site',NULL,'Munyah17/BussPay-App',0),
  ('prj_P4MEAfWKFhg3H0xAiNsFq8NjYdln','tengapos','https://www.tengapos.co.zw',NULL,'Munyah17/tengaPOS',5),
  ('prj_TenderBillHmV4xK9pQw2sN8uJ','tender-bill','https://tender-bill-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/TenderBill',7),
  ('prj_sfs7OprzGuuyRQLjVT7Lwb4au3gG','my-dev-workspace','https://my-dev-workspace.vercel.app/api/health','"database":"healthy"','Munyah17/my-dev-workspace',10),
  ('prj_cjVms9IhUhZhNPK1DWixxxR9MTZs','zim-equipment','https://zim-equipment-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/ZimEquipment',15),
  ('prj_NxJBqywiQKT8WLbgvikZKtOOxMTh','aerotrack-pro-app','https://aerotrack-pro-app-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/AeroTrackPro',20),
  ('prj_6NGH5jn2BwqcBdDt1KvpLmHauWdX','epim-sv4-2-1','https://portal.motions.co.zw',NULL,'Munyah17/EPIMSv4.2.1',25),
  ('prj_2OOFVyVJSoCYXUDolOKLVqHshsUI','tinaye-wayne-comedy','https://tinaye-wayne-comedy-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Tinaye-Wayne-Comedy',40),
  ('prj_FX5gm1FHRRwQXkHDeeNxTV76Rt07','tinaye-wayne-tv','https://tinaye-wayne-tv-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Tinaye-Wayne-Comedy',50),
  ('prj_2b5j5lOwZkJjA2z8LvqkxJxf2JWk','wearsportekv1','https://wearsportek.shop',NULL,'Munyah17/wearsportekv1',55),
  ('prj_wuWWyanUqIuDcxGNcaDS40X6EWwH','e-ticket','https://www.eticket.co.zw',NULL,'Munyah17/eTicketZW09',60),
  ('prj_PtegOy4b7npJ9qjOLHLjdncKDcNe','lazypostapp','https://lazypostapp.vercel.app',NULL,'Munyah17/lazypostapp',65),
  ('prj_DBx7PvMnUOGSM2vBH79ox986ru4Q','megadeals-online-shop','https://megadeals-online-shop-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Megadeals-Online-Shop',70),
  ('prj_zztQOWvga4MVdLD3AsbtslIythog','invoice-chaser17','https://invoice-chaser17-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/InvoiceChaser17',75),
  ('prj_DV7K4WuDD3wEr99T1c0VepBkOGjn','top-me-app','https://www.topme.co.zw/home',NULL,'Munyah17/TopMeApp',85),
  ('prj_0sgubstSAXmRMNpiLMcow4Z3Wjzj','zee-pay-gateway','https://www.zeepay.online',NULL,'Munyah17/ZeePay-Gateway',90),
  ('prj_BrM1304J8G2wRHLBUj3m3q31hwR6','carguviapp','https://carguviapp-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/carguviapp',100),
  ('prj_0arE2V5FxsKoxyA3GFYt52E6ROve','solablisswebsite','https://solablisswebsite-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/solablisswebsite',105),
  ('prj_bd3dgV2ToU1PR1c6WRANn0nWocOP','drpt-budget-tracker','https://www.wellspend.site',NULL,'Munyah17/drpt-budget-tracker',110),
  ('prj_vBrEwoYEAQ4KlEG605fScYlTycC5','motions-website','https://motions.co.zw',NULL,'Munyah17/motions-website',115),
  ('prj_a49UvQZcl2tNjf9oIrQdnTSvPeXb','jc-bot','https://jc-bot-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/JC-Bot',125),
  ('prj_XKyXr27hYpF0sP8Gzl3EbjDViIrE','spineazy','https://spineazy-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Spineazy-Official',130),
  ('prj_Kh9miXyp3O63GBcuiCYPYszygwFG','epaysmartzw','https://www.epaysmart.live',NULL,'Munyah17/ePay-Smart-Live',135),
  ('prj_1UP50LuGHokurOnn2tMYNFoPFdU2','eazybet','https://www.eazybet.co.zw',NULL,'Munyah17/EazybetFL',140),
  ('prj_gMCyZcRTueahcqP46keBkZawHOgd','image-shrink-app','https://image-shrink-app-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/ImageShrink-App',150),
  ('prj_0cB7oO2KtZCGQnlgZYXCffIHnNTh','fastgo','https://fastgo-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/FastGo',155),
  ('prj_SRqCdMaDPZT9Qd6Zvc2pKNwnDt7x','zim-travelmate-ai','https://zim-travelmate-ai-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/ZimVisitorsInsuranceGateway',160),
  ('prj_wNeiaBHILau6ilJkixkMxcJWGyyy','laptech-shop','https://www.laptech.co.zw',NULL,'Munyah17/LapTech-App',170),
  ('prj_vh0W4Kjxhks2zUCJJmnz8s3Lrm9x','nailtechapp','https://nailtechapp-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/nailtechapp',175),
  ('prj_sf2gHHXFbQJvcGW9Z9hzq7ZTYmUF','ka-rent-vehicle-hire-system','https://rentacar.munya.co.zw',NULL,'Munyah17/KaRent-Vehicle-Hire-System',180),
  ('prj_dDOPE2oaSAmaJ70aiLU1M2KeX1WN','zim-visitors-insurance-gateway','https://zim-visitors-insurance-gateway-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/ZimVisitorsInsuranceGateway',190),
  ('prj_XuOQVGDJ10DB1kxh7HDPwlMFIqE9','smart-pilater-kombi-pay','https://smart-pilater-kombi-pay-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/SmartPilater',195),
  ('prj_0cQ6e7LhJA1DOHjLMqamHDkKGZrb','wifi-hotspot-management-system','https://wifi-hotspot-management-system-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Wifi-Hotspot-Management-System',200),
  ('prj_nJh0YFRjp7Y7gIGasewHOEXrAF5t','mutapa-heritage-awards','https://mutapa-heritage-awards-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Mutapa-Heritage-Awards',205),
  ('prj_M1jel6VtQbtqo1LKM7gtQfLCyw3G','mufasa-shop','https://www.mufasagadgets.co.zw',NULL,'Munyah17/MufasaShop',210),
  ('prj_RxAyAyxnrM5UEQUPEMkBfJjVBCIB','smart-learner-lm-sx','https://smart-learner-lm-sx-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/SmartLearnerLMSx',215)
)
INSERT INTO workspace_private.monitors
  (project_id,environment,kind,name,url,expected_status,phrase,interval_seconds,timeout_seconds,failure_threshold,recovery_threshold,next_due)
SELECT t.id,'Production','availability',t.name||' production',t.url,200,t.phrase,300,10,2,1,
       clock_timestamp()+make_interval(secs=>t.stagger)
FROM targets t
WHERE NOT EXISTS (
  SELECT 1 FROM workspace_private.monitors m WHERE m.project_id=t.id AND m.environment='Production'
);
-- Refresh stale URLs/phrases on existing production availability monitors.
WITH targets(id,name,url,phrase,repository,stagger) AS (
VALUES
  ('prj_hpCcLaOo8U2xOlMXqi1550n2hLmU','buspay-app','https://www.buspay.site',NULL,'Munyah17/BussPay-App',0),
  ('prj_P4MEAfWKFhg3H0xAiNsFq8NjYdln','tengapos','https://www.tengapos.co.zw',NULL,'Munyah17/tengaPOS',5),
  ('prj_TenderBillHmV4xK9pQw2sN8uJ','tender-bill','https://tender-bill-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/TenderBill',7),
  ('prj_sfs7OprzGuuyRQLjVT7Lwb4au3gG','my-dev-workspace','https://my-dev-workspace.vercel.app/api/health','"database":"healthy"','Munyah17/my-dev-workspace',10),
  ('prj_cjVms9IhUhZhNPK1DWixxxR9MTZs','zim-equipment','https://zim-equipment-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/ZimEquipment',15),
  ('prj_NxJBqywiQKT8WLbgvikZKtOOxMTh','aerotrack-pro-app','https://aerotrack-pro-app-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/AeroTrackPro',20),
  ('prj_6NGH5jn2BwqcBdDt1KvpLmHauWdX','epim-sv4-2-1','https://portal.motions.co.zw',NULL,'Munyah17/EPIMSv4.2.1',25),
  ('prj_2OOFVyVJSoCYXUDolOKLVqHshsUI','tinaye-wayne-comedy','https://tinaye-wayne-comedy-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Tinaye-Wayne-Comedy',40),
  ('prj_FX5gm1FHRRwQXkHDeeNxTV76Rt07','tinaye-wayne-tv','https://tinaye-wayne-tv-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Tinaye-Wayne-Comedy',50),
  ('prj_2b5j5lOwZkJjA2z8LvqkxJxf2JWk','wearsportekv1','https://wearsportek.shop',NULL,'Munyah17/wearsportekv1',55),
  ('prj_wuWWyanUqIuDcxGNcaDS40X6EWwH','e-ticket','https://www.eticket.co.zw',NULL,'Munyah17/eTicketZW09',60),
  ('prj_PtegOy4b7npJ9qjOLHLjdncKDcNe','lazypostapp','https://lazypostapp.vercel.app',NULL,'Munyah17/lazypostapp',65),
  ('prj_DBx7PvMnUOGSM2vBH79ox986ru4Q','megadeals-online-shop','https://megadeals-online-shop-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Megadeals-Online-Shop',70),
  ('prj_zztQOWvga4MVdLD3AsbtslIythog','invoice-chaser17','https://invoice-chaser17-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/InvoiceChaser17',75),
  ('prj_DV7K4WuDD3wEr99T1c0VepBkOGjn','top-me-app','https://www.topme.co.zw/home',NULL,'Munyah17/TopMeApp',85),
  ('prj_0sgubstSAXmRMNpiLMcow4Z3Wjzj','zee-pay-gateway','https://www.zeepay.online',NULL,'Munyah17/ZeePay-Gateway',90),
  ('prj_BrM1304J8G2wRHLBUj3m3q31hwR6','carguviapp','https://carguviapp-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/carguviapp',100),
  ('prj_0arE2V5FxsKoxyA3GFYt52E6ROve','solablisswebsite','https://solablisswebsite-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/solablisswebsite',105),
  ('prj_bd3dgV2ToU1PR1c6WRANn0nWocOP','drpt-budget-tracker','https://www.wellspend.site',NULL,'Munyah17/drpt-budget-tracker',110),
  ('prj_vBrEwoYEAQ4KlEG605fScYlTycC5','motions-website','https://motions.co.zw',NULL,'Munyah17/motions-website',115),
  ('prj_a49UvQZcl2tNjf9oIrQdnTSvPeXb','jc-bot','https://jc-bot-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/JC-Bot',125),
  ('prj_XKyXr27hYpF0sP8Gzl3EbjDViIrE','spineazy','https://spineazy-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Spineazy-Official',130),
  ('prj_Kh9miXyp3O63GBcuiCYPYszygwFG','epaysmartzw','https://www.epaysmart.live',NULL,'Munyah17/ePay-Smart-Live',135),
  ('prj_1UP50LuGHokurOnn2tMYNFoPFdU2','eazybet','https://www.eazybet.co.zw',NULL,'Munyah17/EazybetFL',140),
  ('prj_gMCyZcRTueahcqP46keBkZawHOgd','image-shrink-app','https://image-shrink-app-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/ImageShrink-App',150),
  ('prj_0cB7oO2KtZCGQnlgZYXCffIHnNTh','fastgo','https://fastgo-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/FastGo',155),
  ('prj_SRqCdMaDPZT9Qd6Zvc2pKNwnDt7x','zim-travelmate-ai','https://zim-travelmate-ai-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/ZimVisitorsInsuranceGateway',160),
  ('prj_wNeiaBHILau6ilJkixkMxcJWGyyy','laptech-shop','https://www.laptech.co.zw',NULL,'Munyah17/LapTech-App',170),
  ('prj_vh0W4Kjxhks2zUCJJmnz8s3Lrm9x','nailtechapp','https://nailtechapp-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/nailtechapp',175),
  ('prj_sf2gHHXFbQJvcGW9Z9hzq7ZTYmUF','ka-rent-vehicle-hire-system','https://rentacar.munya.co.zw',NULL,'Munyah17/KaRent-Vehicle-Hire-System',180),
  ('prj_dDOPE2oaSAmaJ70aiLU1M2KeX1WN','zim-visitors-insurance-gateway','https://zim-visitors-insurance-gateway-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/ZimVisitorsInsuranceGateway',190),
  ('prj_XuOQVGDJ10DB1kxh7HDPwlMFIqE9','smart-pilater-kombi-pay','https://smart-pilater-kombi-pay-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/SmartPilater',195),
  ('prj_0cQ6e7LhJA1DOHjLMqamHDkKGZrb','wifi-hotspot-management-system','https://wifi-hotspot-management-system-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Wifi-Hotspot-Management-System',200),
  ('prj_nJh0YFRjp7Y7gIGasewHOEXrAF5t','mutapa-heritage-awards','https://mutapa-heritage-awards-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/Mutapa-Heritage-Awards',205),
  ('prj_M1jel6VtQbtqo1LKM7gtQfLCyw3G','mufasa-shop','https://www.mufasagadgets.co.zw',NULL,'Munyah17/MufasaShop',210),
  ('prj_RxAyAyxnrM5UEQUPEMkBfJjVBCIB','smart-learner-lm-sx','https://smart-learner-lm-sx-mmuzvi-8946s-projects.vercel.app',NULL,'Munyah17/SmartLearnerLMSx',215)
)
UPDATE workspace_private.monitors m SET url=t.url, phrase=t.phrase
FROM targets t
WHERE m.project_id=t.id AND m.environment='Production' AND m.kind='availability'
  AND (m.url IS DISTINCT FROM t.url OR m.phrase IS DISTINCT FROM t.phrase);
-- Drop ignored apps: no linked git repo, side/test deploys, duplicate IMS versions.
-- Children are deleted first so foreign keys to monitors/check history do not block.
CREATE TEMP TABLE drop_ids ON COMMIT DROP AS
SELECT unnest(ARRAY[
  'quickbiz-erp','prj_dpOdb1rTj2CCM1g6TTtkgNhqaEt2',
  'tinaye-wayne-comedy-wjhd','prj_7rLi3Eab3e3s5nyNflzRbwf5faaX',
  'jc-bot-qr6t','prj_l5Lqi5slPqW2bTbb3gSazc3nUCNT',
  'zee-pay-gateway-g98f','prj_MqkKvaWI8jcVleagxPLnAsYdut8q',
  'wi-fi-hotspot-systemv2-1','prj_3VjEJPBYujs7SY04Lbg7RspNFopA',
  'v0-ppi-trucks-clone-1l','prj_XzPac7SOcHxN45rvE7oYLbyNxwNg',
  'imsv3','prj_XEuJJgIqNA8AovtTm1ZRyvJaNjWh',
  'tariqifyims-motions','prj_wr7jVTUiTXaCDEnehuC3zMyG6inx',
  'enpasent-im-sv2-3-1','prj_deomc4eKQaDjcF911uGbjw1A1YE4',
  'enpassentims-website','prj_dRZIa3SwVeKGGP2Zblj4ycN4L5q9',
  'web','v0-she-thrifts-zw-website']) AS id;
CREATE TEMP TABLE drop_monitors ON COMMIT DROP AS
SELECT m.id FROM workspace_private.monitors m JOIN drop_ids d ON m.project_id=d.id;
DELETE FROM workspace_private.monitoring_events e
  WHERE e.monitor_id IN (SELECT id FROM drop_monitors)
  OR e.run_id IN (SELECT r.id FROM workspace_private.check_runs r WHERE r.monitor_id IN (SELECT id FROM drop_monitors))
  OR e.incident_id IN (SELECT i.id FROM workspace_private.incidents i WHERE i.monitor_id IN (SELECT id FROM drop_monitors));
DELETE FROM workspace_private.incidents WHERE monitor_id IN (SELECT id FROM drop_monitors);
DELETE FROM workspace_private.check_attempts a
  WHERE a.run_id IN (SELECT r.id FROM workspace_private.check_runs r WHERE r.monitor_id IN (SELECT id FROM drop_monitors));
DELETE FROM workspace_private.check_runs WHERE monitor_id IN (SELECT id FROM drop_monitors);
DELETE FROM workspace_private.maintenance_windows WHERE monitor_id IN (SELECT id FROM drop_monitors);
DELETE FROM workspace_private.monitors WHERE id IN (SELECT id FROM drop_monitors);
DELETE FROM workspace_private.monitor_environments WHERE project_id IN (SELECT id FROM drop_ids);
DELETE FROM workspace_private.project_access WHERE project_id IN (SELECT id FROM drop_ids);
DELETE FROM workspace_private.workflows WHERE project_id IN (SELECT id FROM drop_ids);
-- Skip project rows that carry tickets or release connections; those need a manual look.
DELETE FROM workspace_private.projects p WHERE p.id IN (SELECT id FROM drop_ids)
  AND NOT EXISTS (SELECT 1 FROM workspace_private.tickets t WHERE t.project_id=p.id)
  AND NOT EXISTS (SELECT 1 FROM workspace_private.maintenance_connections c WHERE c.project_id=p.id);
COMMIT;
