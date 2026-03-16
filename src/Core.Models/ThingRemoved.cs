using BigRedProf.Data.Core;

namespace BigRedProf.Storage.Core.Models
{
	[GeneratePackRat(StorageSchema.ThingStored)]
	public class ThingRemoved
	{
		#region properties
		[PackField(1, CoreSchema.Code)]
		public Code Key
		{
			get;
			set;
		} = default!;
		#endregion
	}
}

