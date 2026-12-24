# R8 full mode strips default constructors for classes matched only by
# `-keep class ...` without member specifications.
# Room instantiates generated *_Impl databases (including WorkManager's
# WorkDatabase_Impl) via reflection using the no-arg constructor.
-keep class * extends androidx.room.RoomDatabase {
    public <init>();
}
-keep class androidx.work.impl.WorkDatabase_Impl {
    public <init>();
}
