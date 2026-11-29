package org.mtr.init;

import net.minecraftforge.client.ConfigScreenHandler;
import net.minecraftforge.fml.ModLoadingContext;
import org.mtr.mapping.holder.Screen;
import org.mtr.mod.InitClient;
import org.mtr.mod.screen.ConfigScreen;

public final class MTRClient {

	private MTRClient() {
	}

	public static void init() {
		ModLoadingContext.get().registerExtensionPoint(ConfigScreenHandler.ConfigScreenFactory.class, () -> new ConfigScreenHandler.ConfigScreenFactory((minecraft, parent) -> new ConfigScreen(parent == null ? null : new Screen(parent))));
		InitClient.init();
	}
}
