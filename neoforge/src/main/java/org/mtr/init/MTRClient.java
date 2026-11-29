package org.mtr.init;

import net.neoforged.fml.ModContainer;
import net.neoforged.neoforge.client.gui.IConfigScreenFactory;
import org.mtr.mapping.holder.Screen;
import org.mtr.mod.InitClient;
import org.mtr.mod.screen.ConfigScreen;

public final class MTRClient {

	private MTRClient() {
	}

	public static void init(ModContainer modContainer) {
		modContainer.registerExtensionPoint(IConfigScreenFactory.class, (container, parent) -> new ConfigScreen(parent == null ? null : new Screen(parent)));
		InitClient.init();
	}
}
