package
{
   import Shared.AS3.ItemListEntryBase;
   import Shared.GlobalFunc;
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   public class ItemListEntry extends ItemListEntryBase
   {
      
      public static const LMK_DOC:String = "legendarymods_known";
      
      public static var LmkKnown:Object = null;
      
      public var LeftIcon_mc:MovieClip;
      
      public var FavoriteIcon_mc:MovieClip;
      
      public var TaggedForSearchIcon_mc:MovieClip;
      
      public var questItemIcon_mc:MovieClip;
      
      public var SetBonusIcon_mc:MovieClip;
      
      public var ItemLockIcon_mc:MovieClip;
      
      protected var BaseTextFieldWidth:uint;
      
      protected var BaseTextFieldX:Number;
      
      public function ItemListEntry()
      {
         super();
         this.BaseTextFieldWidth = textField.width;
         this.BaseTextFieldX = textField.x;
      }
      
      public static function lmkStorage(param1:Object) : Object
      {
         var o:Object = param1;
         var guard:int = 0;
         while(o != null && guard++ < 40)
         {
            try
            {
               if(o.__SFCodeObj != null && o.__SFCodeObj.modStorage != null)
               {
                  return o.__SFCodeObj.modStorage;
               }
            }
            catch(e1:Error)
            {
            }
            try
            {
               if(o["Menu_mc"] != null && o["Menu_mc"].__SFCodeObj != null && o["Menu_mc"].__SFCodeObj.modStorage != null)
               {
                  return o["Menu_mc"].__SFCodeObj.modStorage;
               }
            }
            catch(e2:Error)
            {
            }
            try
            {
               if(o["BaseInstance"] != null && o["BaseInstance"].__SFCodeObj != null && o["BaseInstance"].__SFCodeObj.modStorage != null)
               {
                  return o["BaseInstance"].__SFCodeObj.modStorage;
               }
            }
            catch(e3:Error)
            {
            }
            try
            {
               o = o.parent;
            }
            catch(e4:Error)
            {
               o = null;
            }
         }
         return null;
      }
      
      public static function lmkParse(param1:String) : Object
      {
         var res:Object = {};
         if(param1 == null)
         {
            return res;
         }
         var t:int = 1;
         while(t <= 4)
         {
            var key:String = "\"t" + t + "\":\"";
            var i:int = param1.indexOf(key);
            if(i >= 0)
            {
               i += key.length;
               var j:int = param1.indexOf("\"",i);
               if(j >= 0)
               {
                  res["t" + t] = param1.substring(i,j);
               }
            }
            t++;
         }
         return res;
      }
      
      public static function lmkBuild(param1:Object) : String
      {
         var parts:Array = ["\"v\":1"];
         var t:int = 1;
         while(t <= 4)
         {
            if(param1["t" + t] != null)
            {
               parts.push("\"t" + t + "\":\"" + param1["t" + t] + "\"");
            }
            t++;
         }
         return "{" + parts.join(",") + "}";
      }
      
      public static function lmkStars(param1:String) : int
      {
         var n:int = 0;
         while(n < param1.length && (param1.charCodeAt(n) == 172 || param1.charCodeAt(n) == 9733))
         {
            n++;
         }
         return n;
      }
      
      public static function lmkClean(param1:String) : String
      {
         return param1.split("\"").join("").split("\\").join("").split("|").join("");
      }
      
      public static function lmkCount(param1:String) : int
      {
         var n:int = 0;
         var i:int = 0;
         while(i < param1.length)
         {
            if(param1.charCodeAt(i) == 172 || param1.charCodeAt(i) == 9733)
            {
               n++;
            }
            i++;
         }
         return n;
      }

      public static function lmkJunk(c:int) : Boolean
      {
         return c <= 47 || c >= 58 && c <= 64 || c >= 91 && c <= 96 || c >= 123 && c <= 191 || c >= 8192 && c <= 11263 || c >= 55296 && c <= 63743 || c >= 65024 && c <= 65039;
      }

      public static function lmkKey(param1:String) : String
      {
         var n:int = lmkCount(param1);
         var r:String = param1;
         var f:int = 0;
         var l:int = -1;
         var i:int = 0;
         while(i < param1.length)
         {
            if(param1.charCodeAt(i) == 172 || param1.charCodeAt(i) == 9733)
            {
               if(l < 0)
               {
                  f = i;
               }
               l = i;
            }
            i++;
         }
         if(l >= 0)
         {
            r = param1.substr(l + 1);
            if(r.replace(/[\s\[\]{}<>()]/g,"").length == 0)
            {
               r = param1.substr(0,f);
            }
         }
         r = r.split(String.fromCharCode(172)).join(" ").split(String.fromCharCode(9733)).join(" ");
         r = r.replace(/\[[^\]]*\]|\{[^}]*\}|<[^>]*>/g," ");
         var a:int = 0;
         var b:int = r.length;
         while(a < b && lmkJunk(r.charCodeAt(a)))
         {
            a++;
         }
         while(b > a && lmkJunk(r.charCodeAt(b - 1)))
         {
            b--;
         }
         return n + ":" + r.substring(a,b).replace(/\s+/g," ");
      }
      
      public static function lmkTag(param1:Object, param2:String) : String
      {
         var tier:int;
         var st:Object;
         var doc:Object;
         var t:int;
         var set:Object;
         var n:String;
         var known:Object;
         try
         {
            tier = lmkCount(param2);
            if(tier > 4)
            {
               return "";
            }
            if(LmkKnown == null)
            {
               st = lmkStorage(param1);
               if(st == null)
               {
                  return "";
               }
               doc = lmkParse(st.load(LMK_DOC) as String);
               LmkKnown = {};
               t = 1;
               while(t <= 4)
               {
                  if(doc["t" + t] != null)
                  {
                     set = {};
                     for each(n in String(doc["t" + t]).split("|"))
                     {
                        n = lmkKey(n);
                        set[n] = true;
                        set["0" + n.substr(n.indexOf(":"))] = true;
                     }
                     LmkKnown["t" + t] = set;
                  }
                  t++;
               }
            }
            n = lmkKey(lmkClean(param2));
            if(n.charAt(n.length - 1) == ":")
            {
               return "";
            }
            t = tier > 0 ? tier : 1;
            while(t <= (tier > 0 ? tier : 4))
            {
               known = LmkKnown["t" + t];
               if(known != null && known[n] == true)
               {
                  return " " + String.fromCharCode(8730);
               }
               t++;
            }
            return "";
         }
         catch(e:Error)
         {
         }
         return "";
      }
      
      override public function SetEntryText(param1:Object, param2:String) : *
      {
         var _loc9_:Object = null;
         super.SetEntryText(param1,param2);
         var _loc3_:* = GlobalFunc.BuildStarsGlyphString(param1);
         var _loc4_:int = 0;
         if(param1.barterCount != undefined)
         {
            _loc4_ = GlobalFunc.Clamp(param1.barterCount,0,param1.count);
         }
         var _loc5_:uint = param1.count - _loc4_;
         if(param1.numLegendaryStars > 0)
         {
            textField.appendText(_loc3_);
            this.TruncateSingleLineLegendary(textField,param1.numLegendaryStars,GlobalFunc.MAX_TRUNCATED_TEXT_LENGTH);
         }
         else
         {
            GlobalFunc.SetText(textField,textField.text,false,false,true);
         }
         if(_loc5_ != 1)
         {
            textField.appendText(" (" + _loc5_ + ")");
         }
         if(param1.isLearnedRecipe)
         {
            textField.text = "$$Known " + textField.text;
         }
         var lmk:String = lmkTag(this,String(param1.text));
         if(lmk.length > 0)
         {
            textField.text += lmk;
         }
         GlobalFunc.SetText(textField,textField.text,false);
         if(this.LeftIcon_mc != null)
         {
            SetColorTransform(this.LeftIcon_mc,this.selected);
            this.LeftIcon_mc.EquipIcon_mc.visible = param1.equipState != 0 && !(SecureTrade.IsTransferLockingFeatureEnabled && param1.isTransferLocked);
            this.LeftIcon_mc.BestIcon_mc.visible = param1.inContainer && param1.bestInClass;
            if(this.LeftIcon_mc.BarterIcon_mc)
            {
               this.LeftIcon_mc.BarterIcon_mc.visible = _loc4_ < 0;
            }
            if(this.LeftIcon_mc.ItemLockIcon_mc)
            {
               this.LeftIcon_mc.ItemLockIcon_mc.visible = SecureTrade.IsTransferLockingFeatureEnabled && param1.isTransferLocked;
               this.LeftIcon_mc.ItemLockIcon_mc.gotoAndStop(param1.equipState != 0 ? "isEquipped" : "isUnequipped");
            }
         }
         var _loc6_:Array = [];
         _loc6_.push({
            "clip":this.FavoriteIcon_mc,
            "visible":param1.favorite > 0
         });
         _loc6_.push({
            "clip":this.questItemIcon_mc,
            "visible":param1.isQuestItem || param1.isSharedQuestItem
         });
         _loc6_.push({
            "clip":this.TaggedForSearchIcon_mc,
            "visible":param1.taggedForSearch
         });
         _loc6_.push({
            "clip":this.SetBonusIcon_mc,
            "visible":param1.isSetItem
         });
         if(this.questItemIcon_mc)
         {
            this.questItemIcon_mc.gotoAndStop(param1.isSharedQuestItem ? "shared" : "local");
         }
         if(this.SetBonusIcon_mc)
         {
            this.SetBonusIcon_mc.gotoAndStop(Boolean(param1.isSetBonusActive) && param1.equipState != 0 ? "active" : "inactive");
         }
         var _loc7_:* = this.textField.getLineMetrics(0).width + this.textField.x;
         var _loc8_:* = 10;
         var _loc10_:* = 0;
         while(_loc10_ < _loc6_.length)
         {
            _loc9_ = _loc6_[_loc10_];
            if(_loc9_.clip != null)
            {
               _loc9_.clip.visible = _loc9_.visible;
               if(_loc9_.visible == true)
               {
                  SetColorTransform(_loc9_.clip,this.selected);
                  _loc9_.clip.x = _loc7_ + _loc8_;
                  _loc8_ += _loc9_.clip.width + 3;
               }
            }
            _loc10_++;
         }
         textField.width = this.BaseTextFieldWidth - _loc8_;
      }
      
      public function TruncateSingleLineLegendary(param1:TextField, param2:int, param3:*) : *
      {
         var _loc4_:int = 0;
         var _loc5_:String = null;
         var _loc6_:String = null;
         if(param1.text.length > param3)
         {
            _loc4_ = param1.text.length - param3;
            _loc5_ = param1.text.substr(0,param1.text.length - param2);
            _loc6_ = param1.text.substr(param1.text.length - param2,param2);
            param1.text = _loc5_;
            param1.replaceText(param1.length - _loc4_ - param2,param1.length,"…");
            param1.appendText(_loc6_);
         }
      }
   }
}

