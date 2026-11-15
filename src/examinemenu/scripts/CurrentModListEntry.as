package
{
   import Shared.AS3.BSScrollingListEntry;
   import scaleform.gfx.Extensions;
   import scaleform.gfx.TextFieldEx;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol307")]
   public class CurrentModListEntry extends BSScrollingListEntry
   {
      
      public function CurrentModListEntry()
      {
         super();
         Extensions.enabled = true;
         TextFieldEx.setTextAutoSize(textField,"shrink");
      }
      
      override public function SetEntryText(param1:Object, param2:String) : *
      {
         var lmk:String;
         super.SetEntryText(param1,param2);
         try
         {
            if(param1 != null && param1.text != null && textField != null)
            {
               lmk = ExamineMenu.lmkSuffix(this,String(param1.text));
               if(lmk.length > 0)
               {
                  textField.text += lmk;
               }
            }
         }
         catch(e:Error)
         {
         }
      }
   }
}

