using BigRedProf.Data.Core;
using System;

namespace BigRedProf.Storage.Core
{
	public interface IStore
	{
		#region methods
		/// <summary>
		/// Stores something for later retrieval.
		/// </summary>
		/// <param name="key">The key by which the item can be retrieved.</param>
		/// <param name="thing">The thing to store.</param>
		void StoreSomething(Code key, Code thing);
		
		/// <summary>
		/// Retrieves something from storage.
		/// </summary>
		/// <param name="key">The look-up key for the thing.</param>
		/// <returns>The thing.</returns>
		Code RetrieveSomething(Code key);
		
		/// <summary>
		/// Removes something from storage after which it can no longer
		/// be retrieved.
		/// </summary>
		/// <param name="key">The look-up key for the thing.</param>
		void RemoveSomething(Code key);
		#endregion
	}
}
